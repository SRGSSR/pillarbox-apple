//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Foundation
import Testing

struct MoviePackageTests {
    @Test
    func extractKeyUrisFromEmptyPlaylist() {
        #expect(MoviePackage.extractKeyUris(from: "").isEmpty)
    }

    @Test
    func extractKeyUrisFromMasterPlaylist() {
        // swiftlint:disable:previous inclusive_language
        #expect(MoviePackage.extractKeyUris(
            from: """
                #EXTM3U
                #EXT-X-SESSION-KEY:METHOD=AES-128,URI="http://localhost/serve.key"
                """
        ) == [
            "http://localhost/serve.key"
        ])
    }

    @Test
    func extractKeyUrisFromMediaPlaylist() {
        #expect(MoviePackage.extractKeyUris(
            from: """
                #EXTM3U
                #EXT-X-TARGETDURATION:2
                #EXT-X-KEY:METHOD=AES-128,URI="http://localhost/serve.key?session=1",IV=0x00000000000000000000000000000001
                #EXTINF:2.000,
                seg-1.ts
                #EXT-X-KEY:METHOD=SAMPLE-AES,URI="skd://key",KEYFORMAT="com.apple.streamingkeydelivery"
                #EXTINF:2.000,
                seg-2.ts
                #EXT-X-KEY:METHOD=AES-128,URI="data:application/octet-stream;base64,AAAAAAAAAAAAAAAAAAAAAA=="
                #EXTINF:2.000,
                seg-3.ts
                #EXT-X-KEY:METHOD=AES-128,IV=0x00000000000000000000000000000001,URI="https://localhost/serve.key?session=4"
                #EXTINF:2.000,
                seg-4.ts
                #EXT-X-KEY:URI="https://localhost/serve.key?session=5",METHOD=SAMPLE-AES
                #EXTINF:2.000,
                seg-5.ts
                #EXT-X-KEY:URI="serve.key?session=6",METHOD=AES-128
                #EXTINF:2.000,
                seg-6.ts
                #EXT-X-KEY:URI="//localhost/serve.key?session=7",METHOD=AES-128
                #EXTINF:2.000,
                seg-7.ts
                #EXT-X-KEY:METHOD=NONE
                #EXTINF:2.000,
                seg-8.ts
                """
        ) == [
            "http://localhost/serve.key?session=1",
            "https://localhost/serve.key?session=4",
            "serve.key?session=6",
            "//localhost/serve.key?session=7",
        ])
    }

    @Test
    func replaceUrlWithData() {
        #expect(MoviePackage.replaceUri(
            "http://localhost/serve.key",
            with: Data(repeating: 1, count: 16),
            in: """
                #EXTM3U
                #EXT-X-SESSION-KEY:METHOD=AES-128,URI="http://localhost/serve.key"
                """
        ) == """
            #EXTM3U
            #EXT-X-SESSION-KEY:METHOD=AES-128,URI="data:application/octet-stream;base64,AQEBAQEBAQEBAQEBAQEBAQ=="
            """)
    }

    @Test
    func inlineAES128Keys() async {
        let playlist = await MoviePackage.inlineAES128Keys(
            in: """
                #EXTM3U
                #EXT-X-SESSION-KEY:METHOD=AES-128,URI="http://localhost:8123/aes128/test.key"
                #EXT-X-SESSION-KEY:METHOD=AES-128,URI="test.key"
                #EXT-X-SESSION-KEY:METHOD=AES-128,URI="data:application/octet-stream;base64,AQEBAQEBAQEBAQEBAQEBAQ=="
                """,
            relativeTo: URL(string: "http://localhost:8123/aes128/")!
        )
        #expect(playlist == """
            #EXTM3U
            #EXT-X-SESSION-KEY:METHOD=AES-128,URI="data:application/octet-stream;base64,AQEBAQEBAQEBAQEBAQEBAQ=="
            #EXT-X-SESSION-KEY:METHOD=AES-128,URI="data:application/octet-stream;base64,AQEBAQEBAQEBAQEBAQEBAQ=="
            #EXT-X-SESSION-KEY:METHOD=AES-128,URI="data:application/octet-stream;base64,AQEBAQEBAQEBAQEBAQEBAQ=="
            """)
    }
}
