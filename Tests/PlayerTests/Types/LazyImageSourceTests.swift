//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Foundation
import PillarboxExpectations
import Testing

struct LazyImageSourceTests {
    @Test
    func none() async {
        await expectAtLeastEqualPublished(
            values: [.none],
            from: ImageSource.none.lazyImageSourcePublisher()
        )
    }

    @Test
    func image() async {
        let imageData = Data()
        await expectAtLeastEqualPublished(
            values: [.image(imageData)],
            from: ImageSource.image(imageData).lazyImageSourcePublisher()
        )
    }

    @Test
    func nonLoadedImageForValidUrl() async throws {
        let url = try #require(Bundle.module.url(forResource: "pixel", withExtension: "jpg"))
        let source = ImageSource.url(standardResolution: url)
        await expectAtLeastEqualPublished(
            values: [.url(standardResolution: url)],
            from: source.lazyImageSourcePublisher()
        )
    }

    @Test
    func loadedImageForValidUrl() async throws {
        let url = try #require(Bundle.module.url(forResource: "pixel", withExtension: "jpg"))
        let source = ImageSource.url(standardResolution: url)
        await expectAtLeastEqualPublished(
            values: [.url(standardResolution: url), .image(try Data(contentsOf: url))],
            from: source.lazyImageSourcePublisher()
        ) {
            source.fetchData()
        }
    }

    @Test
    func failingUrl() async {
        let url = URL(string: "https://localhost:8123/missing.jpg")!
        let source = ImageSource.url(standardResolution: url)
        await expectEqualPublished(
            values: [.url(standardResolution: url)],
            from: source.lazyImageSourcePublisher(),
            during: .milliseconds(100)
        ) {
            source.fetchData()
        }
    }
}
