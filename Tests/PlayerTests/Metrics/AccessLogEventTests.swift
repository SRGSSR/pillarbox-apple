//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Testing

struct AccessLogEventTests {
    @Test
    func negativeValues() {
        let event = AccessLogEvent(
            uri: nil,
            serverAddress: nil,
            playbackStartDate: nil,
            playbackSessionId: nil,
            playbackStartOffset: -1,
            playbackType: nil,
            startupTime: -1,
            observedBitrateStandardDeviation: -1,
            indicatedBitrate: -1,
            observedBitrate: -1,
            averageAudioBitrate: -1,
            averageVideoBitrate: -1,
            indicatedAverageBitrate: -1,
            numberOfServerAddressChanges: -1,
            mediaRequestsWWAN: -1,
            transferDuration: -1,
            numberOfBytesTransferred: -1,
            numberOfMediaRequests: -1,
            playbackDuration: -1,
            numberOfDroppedVideoFrames: -1,
            numberOfStalls: -1,
            segmentsDownloadedDuration: -1,
            downloadOverdue: -1,
            switchBitrate: -1
        )
        #expect(event.playbackStartOffset == nil)
        #expect(event.startupTime == nil)
        #expect(event.observedBitrateStandardDeviation == nil)
        #expect(event.indicatedBitrate == nil)
        #expect(event.observedBitrate == nil)
        #expect(event.averageAudioBitrate == nil)
        #expect(event.averageVideoBitrate == nil)
        #expect(event.indicatedAverageBitrate == nil)
        #expect(event.numberOfServerAddressChanges == 0)
        #expect(event.mediaRequestsWWAN == 0)
        #expect(event.transferDuration == 0)
        #expect(event.numberOfBytesTransferred == 0)
        #expect(event.numberOfMediaRequests == 0)
        #expect(event.playbackDuration == 0)
        #expect(event.numberOfDroppedVideoFrames == 0)
        #expect(event.numberOfStalls == 0)
        #expect(event.segmentsDownloadedDuration == 0)
        #expect(event.downloadOverdue == 0)
        #expect(event.switchBitrate == 0)
    }
}
