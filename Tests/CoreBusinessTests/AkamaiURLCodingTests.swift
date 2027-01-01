//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCoreBusiness

import Foundation
import Testing

struct AkamaiURLCodingTests {
    private static let id = "E621E1F8-C36C-495A-93FC-0C247A3E6E5F"

    @Test
    func encoding() {
        #expect(Akamai.encodeUrl(
            URL(string: "http://www.server.com/playlist.m3u8?param1=value1&param2=value2")!,
            id: Self.id
        ) == URL(string: "akamai+E621E1F8-C36C-495A-93FC-0C247A3E6E5F+http://www.server.com/playlist.m3u8?param1=value1&param2=value2"))

        #expect(Akamai.encodeUrl(
            URL(string: "https://www.server.com/playlist.m3u8?param1=value1&param2=value2")!,
            id: Self.id
        ) == URL(string: "akamai+E621E1F8-C36C-495A-93FC-0C247A3E6E5F+https://www.server.com/playlist.m3u8?param1=value1&param2=value2"))
    }

    @Test
    func failedEncoding() {
        #expect(Akamai.encodeUrl(
            URL(string: "//www.server.com/playlist.m3u8?param1=value1&param2=value2")!,
            id: Self.id
        ) == URL(string: "//www.server.com/playlist.m3u8?param1=value1&param2=value2"))
    }

    @Test
    func decoding() {
        #expect(Akamai.decodeUrl(
            URL(string: "akamai+E621E1F8-C36C-495A-93FC-0C247A3E6E5F+http://www.server.com/playlist.m3u8?param1=value1&param2=value2")!,
            id: Self.id
        ) == URL(string: "http://www.server.com/playlist.m3u8?param1=value1&param2=value2"))

        #expect(Akamai.decodeUrl(
            URL(string: "akamai+E621E1F8-C36C-495A-93FC-0C247A3E6E5F+https://www.server.com/playlist.m3u8?param1=value1&param2=value2")!,
            id: Self.id
        ) == URL(string: "https://www.server.com/playlist.m3u8?param1=value1&param2=value2"))
    }

    @Test
    func failedDecoding() {
        #expect(Akamai.decodeUrl(
            URL(string: "http://www.server.com/playlist.m3u8?param1=value1&param2=value2")!,
            id: Self.id
        ) == nil)

        #expect(Akamai.decodeUrl(
            URL(string: "https://www.server.com/playlist.m3u8?param1=value1&param2=value2")!,
            id: Self.id
        ) == nil)

        #expect(Akamai.decodeUrl(
            URL(string: "custom://www.server.com/playlist.m3u8?param1=value1&param2=value2")!,
            id: Self.id
        ) == nil)

        #expect(Akamai.decodeUrl(
            URL(string: "//www.server.com/playlist.m3u8?param1=value1&param2=value2")!,
            id: Self.id
        ) == nil)

        #expect(Akamai.decodeUrl(
            URL(string: "akamai+1111111-1111-1111-1111-111111111111+https://www.server.com/playlist.m3u8?param1=value1&param2=value2")!,
            id: Self.id
        ) == nil)
    }
}
