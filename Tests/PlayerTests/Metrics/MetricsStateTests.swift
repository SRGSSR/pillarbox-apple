//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Foundation
import Testing

struct MetricsStateTests {
    @Test
    func metrics() {
        // swiftlint:disable:previous function_body_length
        let state = MetricsState(with: [
            .init(
                uri: "uri",
                serverAddress: "serverAddress",
                playbackStartDate: Date(timeIntervalSince1970: 1),
                playbackSessionId: "playbackSessionId",
                playbackStartOffset: 2,
                playbackType: "playbackType",
                startupTime: 3,
                observedBitrateStandardDeviation: 4,
                indicatedBitrate: 5,
                observedBitrate: 6,
                averageAudioBitrate: 7,
                averageVideoBitrate: 8,
                indicatedAverageBitrate: 9,
                numberOfServerAddressChanges: 10,
                mediaRequestsWWAN: 11,
                transferDuration: 12,
                numberOfBytesTransferred: 13,
                numberOfMediaRequests: 14,
                playbackDuration: 15,
                numberOfDroppedVideoFrames: 16,
                numberOfStalls: 17,
                segmentsDownloadedDuration: 18,
                downloadOverdue: 19,
                switchBitrate: 20
            ),
        ], at: .init(value: 12, timescale: 1))

        let metrics = state.metrics(from: .empty)
        #expect(metrics.playbackStartDate == Date(timeIntervalSince1970: 1))
        #expect(metrics.time == .init(value: 12, timescale: 1))
        #expect(metrics.uri == "uri")
        #expect(metrics.serverAddress == "serverAddress")
        #expect(metrics.playbackSessionId == "playbackSessionId")
        #expect(metrics.playbackStartOffset == 2)
        #expect(metrics.playbackType == "playbackType")
        #expect(metrics.startupTime == 3)
        #expect(metrics.observedBitrateStandardDeviation == 4)
        #expect(metrics.indicatedBitrate == 5)
        #expect(metrics.observedBitrate == 6)
        #expect(metrics.averageAudioBitrate == 7)
        #expect(metrics.averageVideoBitrate == 8)
        #expect(metrics.indicatedAverageBitrate == 9)

        #expect(metrics.increment.numberOfServerAddressChanges == 10)
        #expect(metrics.increment.mediaRequestsWWAN == 11)
        #expect(metrics.increment.transferDuration == 12)
        #expect(metrics.increment.numberOfBytesTransferred == 13)
        #expect(metrics.increment.numberOfMediaRequests == 14)
        #expect(metrics.increment.playbackDuration == 15)
        #expect(metrics.increment.numberOfDroppedVideoFrames == 16)
        #expect(metrics.increment.numberOfStalls == 17)
        #expect(metrics.increment.segmentsDownloadedDuration == 18)
        #expect(metrics.increment.downloadOverdue == 19)
        #expect(metrics.increment.switchBitrate == 20)

        #expect(metrics.total.numberOfServerAddressChanges == 10)
        #expect(metrics.total.mediaRequestsWWAN == 11)
        #expect(metrics.total.transferDuration == 12)
        #expect(metrics.total.numberOfBytesTransferred == 13)
        #expect(metrics.total.numberOfMediaRequests == 14)
        #expect(metrics.total.playbackDuration == 15)
        #expect(metrics.total.numberOfDroppedVideoFrames == 16)
        #expect(metrics.total.numberOfStalls == 17)
        #expect(metrics.total.segmentsDownloadedDuration == 18)
        #expect(metrics.total.downloadOverdue == 19)
        #expect(metrics.total.switchBitrate == 20)
    }
}

private extension AccessLogEvent {
    init(numberOfStalls: Int = -1) {
        self.init(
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
            numberOfStalls: numberOfStalls,
            segmentsDownloadedDuration: -1,
            downloadOverdue: -1,
            switchBitrate: -1
        )
    }
}
