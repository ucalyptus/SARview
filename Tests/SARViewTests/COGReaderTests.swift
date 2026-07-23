import XCTest
import CTiff

final class COGReaderTests: XCTestCase {
    func testTorontoFixtureHasAReadable16BitOverviewWhenAvailable() throws {
        let fixture = URL(fileURLWithPath: NSHomeDirectory())
            .appending(path: "Downloads/sar_downtown_toronto/sentinel1d_2026-07-10_vv_full.tiff")
        guard FileManager.default.fileExists(atPath: fixture.path) else {
            throw XCTSkip("Toronto COG fixture is not installed on this machine.")
        }
        guard let raster = fixture.path.withCString({ SARViewTiffOpen($0) }) else {
            return XCTFail("libtiff could not open the Toronto COG fixture")
        }
        defer { SARViewTiffClose(raster) }

        let overview = SARViewTiffBestOverview(raster, 2_048)
        var info = SARViewRasterInfo()
        XCTAssertTrue(SARViewTiffInfo(raster, overview, &info))
        XCTAssertEqual(info.bits_per_sample, 16)
        XCTAssertEqual(info.samples_per_pixel, 1)
        XCTAssertGreaterThan(info.width, 0)
        XCTAssertGreaterThan(info.height, 0)

        let count = Int(info.width) * Int(info.height)
        var values = [UInt16](repeating: 0, count: count)
        XCTAssertTrue(values.withUnsafeMutableBufferPointer {
            SARViewTiffReadU16(raster, overview, $0.baseAddress, UInt64($0.count))
        })
        XCTAssertTrue(values.contains(where: { $0 > 0 }))
    }
}
