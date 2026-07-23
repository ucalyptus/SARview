import AppKit
import SwiftUI
import UniformTypeIdentifiers
import CTiff

@main
struct SARViewApp: App {
    var body: some Scene {
        WindowGroup("SARView") {
            ContentView()
                .frame(minWidth: 900, minHeight: 650)
        }
        .windowResizability(.contentMinSize)
    }
}

struct ContentView: View {
    @StateObject private var model = ViewerModel()
    @State private var showImporter = false
    @State private var zoom: CGFloat = 0.05

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button("Open SAR image…") { showImporter = true }
                    .keyboardShortcut("o", modifiers: .command)

                if let name = model.filename {
                    Text(name)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if model.isLoading {
                    ProgressView()
                        .controlSize(.small)
                    Text("Rendering…")
                        .foregroundStyle(.secondary)
                } else if let status = model.status {
                    Text(status)
                        .foregroundStyle(.secondary)
                }

                Divider()
                    .frame(height: 20)

                Button { zoom = max(0.05, zoom / 1.5) } label: {
                    Image(systemName: "minus.magnifyingglass")
                }
                .help("Zoom out")

                Text("\(Int((zoom * 100).rounded()))%")
                    .monospacedDigit()
                    .frame(minWidth: 44)

                Button { zoom = min(8, zoom * 1.5) } label: {
                    Image(systemName: "plus.magnifyingglass")
                }
                .help("Zoom in")

                Button("Reset") { zoom = 0.05 }
                    .help("Reset to a full-scene view")
            }
            .padding(12)
            .background(.bar)

            ZStack {
                Color.black

                if let image = model.image {
                    ZoomableImage(image: image, zoom: $zoom)
                        .padding(10)
                } else {
                    ContentUnavailableView(
                        "Open a SAR image",
                        systemImage: "viewfinder",
                        description: Text("Open a PNG, JPEG, or GeoTIFF. Sentinel-1 COGs are decoded directly from source tiles.")
                    )
                    .foregroundStyle(.white.opacity(0.8))
                }
            }
        }
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [.image, UTType(filenameExtension: "tif")!, UTType(filenameExtension: "tiff")!],
            allowsMultipleSelection: false
        ) { result in
            guard case .success(let urls) = result, let url = urls.first else { return }
            model.open(url)
        }
        .onDrop(of: [.fileURL], isTargeted: nil) { providers in
            guard let provider = providers.first else { return false }
            provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
                guard let data = item as? Data,
                      let url = URL(dataRepresentation: data, relativeTo: nil) else { return }
                DispatchQueue.main.async { model.open(url) }
            }
            return true
        }
        .onChange(of: model.filename) { _, _ in
            zoom = 0.05
        }
    }
}

@MainActor
final class ViewerModel: ObservableObject {
    @Published private(set) var image: NSImage?
    @Published private(set) var filename: String?
    @Published private(set) var status: String?
    @Published private(set) var isLoading = false
    private var currentRequest = UUID()

    func open(_ url: URL) {
        let request = UUID()
        currentRequest = request
        filename = url.lastPathComponent
        status = nil
        image = nil
        isLoading = true

        Task.detached(priority: .userInitiated) {
            do {
                let rendering = try ImageLoader.load(url: url)
                await MainActor.run {
                    guard self.currentRequest == request else {
                        return
                    }
                    self.image = rendering.image
                    self.status = rendering.status
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    guard self.currentRequest == request else { return }
                    self.status = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }

}

enum ImageLoader {
    static func load(url: URL) throws -> RenderedImage {
        let hasSecurityScope = url.startAccessingSecurityScopedResource()
        defer {
            if hasSecurityScope { url.stopAccessingSecurityScopedResource() }
        }

        if ["tif", "tiff"].contains(url.pathExtension.lowercased()) {
            return try ScientificRasterRenderer.render(url: url)
        }

        guard let image = NSImage(contentsOf: url) else {
            throw ViewerError.renderFailed("macOS could not decode this image format.")
        }
        return RenderedImage(image: image, status: "Scroll or pinch to zoom")
    }
}

enum ScientificRasterRenderer {
    static func render(url: URL) throws -> RenderedImage {
        guard let raster = url.path.withCString({ SARViewTiffOpen($0) }) else {
            throw ViewerError.unsupportedCOG
        }
        defer { SARViewTiffClose(raster) }

        let overview = SARViewTiffBestOverview(raster, 2048)
        var info = SARViewRasterInfo()
        guard SARViewTiffInfo(raster, overview, &info),
              info.bits_per_sample == 16, info.samples_per_pixel == 1 else {
            throw ViewerError.unsupportedCOG
        }

        let count = Int(info.width) * Int(info.height)
        var values = [UInt16](repeating: 0, count: count)
        guard values.withUnsafeMutableBufferPointer({ buffer in
            SARViewTiffReadU16(raster, overview, buffer.baseAddress, UInt64(buffer.count))
        }) else {
            throw ViewerError.renderFailed("The COG's source tiles could not be decoded.")
        }

        let limits = displayLimits(values)
        guard let low = limits.low, let high = limits.high, low < high else {
            throw ViewerError.renderFailed("The selected overview contains no displayable source values.")
        }
        guard let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: Int(info.width),
            pixelsHigh: Int(info.height),
            bitsPerSample: 8,
            samplesPerPixel: 1,
            hasAlpha: false,
            isPlanar: false,
            colorSpaceName: .deviceWhite,
            bytesPerRow: Int(info.width),
            bitsPerPixel: 8
        ), let output = bitmap.bitmapData else {
            throw ViewerError.renderFailed("Could not allocate the display surface.")
        }

        let logLow = log1p(Double(low))
        let logRange = log1p(Double(high)) - logLow
        for index in values.indices {
            let value = values[index]
            output[index] = value == 0 ? 0 : UInt8(max(0, min(255, ((log1p(Double(value)) - logLow) / logRange) * 255)))
        }
        let image = NSImage(size: NSSize(width: Int(info.width), height: Int(info.height)))
        image.addRepresentation(bitmap)
        return RenderedImage(
            image: image,
            status: "16-bit source overview • logarithmic display • scroll or pinch to zoom"
        )
    }

    private static func displayLimits(_ values: [UInt16]) -> (low: UInt16?, high: UInt16?) {
        var histogram = [Int](repeating: 0, count: Int(UInt16.max) + 1)
        var sampleCount = 0
        for value in values where value > 0 {
            histogram[Int(value)] += 1
            sampleCount += 1
        }
        guard sampleCount > 0 else { return (nil, nil) }

        let lowTarget = max(1, Int(Double(sampleCount) * 0.01))
        let highTarget = max(lowTarget, Int(Double(sampleCount) * 0.995))
        var cumulative = 0
        var low: UInt16?
        for value in 1...Int(UInt16.max) {
            cumulative += histogram[value]
            if low == nil, cumulative >= lowTarget { low = UInt16(value) }
            if cumulative >= highTarget { return (low, UInt16(value)) }
        }
        return (low, UInt16.max)
    }
}

struct RenderedImage {
    let image: NSImage
    let status: String
}

enum ViewerError: LocalizedError {
    case unsupportedCOG
    case renderFailed(String)

    var errorDescription: String? {
        switch self {
        case .unsupportedCOG:
            "This raster is not a supported 16-bit single-band GeoTIFF/COG."
        case .renderFailed(let detail):
            "Could not render this SAR TIFF. \(detail.prefix(300))"
        }
    }
}

struct ZoomableImage: NSViewRepresentable {
    let image: NSImage
    @Binding var zoom: CGFloat

    func makeNSView(context: Context) -> NSScrollView {
        let imageView = NSImageView()
        imageView.imageScaling = .scaleNone
        imageView.imageAlignment = .alignCenter
        imageView.image = image
        imageView.frame = NSRect(origin: .zero, size: image.size)

        let scrollView = NSScrollView()
        scrollView.documentView = imageView
        scrollView.hasHorizontalScroller = true
        scrollView.hasVerticalScroller = true
        scrollView.allowsMagnification = true
        scrollView.minMagnification = 0.05
        scrollView.maxMagnification = 8
        scrollView.magnification = zoom
        scrollView.backgroundColor = .black
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let imageView = scrollView.documentView as? NSImageView else { return }
        imageView.image = image
        imageView.frame.size = image.size
        if abs(scrollView.magnification - zoom) > 0.001 {
            let center = NSPoint(x: scrollView.documentVisibleRect.midX, y: scrollView.documentVisibleRect.midY)
            scrollView.setMagnification(zoom, centeredAt: center)
        }
    }
}
