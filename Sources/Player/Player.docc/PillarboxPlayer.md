# ``PillarboxPlayer``

@Metadata {
    @PageColor(purple)
}

Craft immersive audiovisual playback experiences.

## Overview

The PillarboxPlayer framework offers a comprehensive suite of tools to seamlessly integrate advanced audiovisual media capabilities into your app:

- Play content with a ``Player`` and display it in the standard AVKit user interface with ``SystemVideoView``, or build a fully custom user interface on top of a simple ``VideoView``.
- Play any type of content from any source by implementing an ``AssetLoader``, which fetches metadata and describes the ``Asset`` that a ``PlayerItem`` plays.
- Download content for offline playback on iOS with a ``Downloader``, reusing the asset loaders you use for streaming.
- Monitor playback with your own ``PlayerItemTracker``, for example for analytics or performance tracking.

@Image(source: player-intro, alt: "A screenshot of a player user interface")

The PillarboxPlayer framework seamlessly integrates with SwiftUI, leveraging its declarative and reactive design principles to enable rapid iteration and refinement of your ideas.

### Use Pillarbox with Swift concurrency

> Warning: Unless documented otherwise, PillarboxPlayer APIs are designed for use exclusively on the main thread. Invoking these APIs from background threads is unsupported and may result in unpredictable behavior.

``Player``, ``Downloader``, ``Download`` and other observable objects are isolated to the main actor, so that the compiler can detect incorrect use. Annotate your own types with `@MainActor` when they create or use them.

Some of the protocols you implement are called in the background, most notably ``AssetLoader`` and ``PlayerItemTracker``. Refer to their documentation for more information.

Seek and skip methods are available with a completion handler or as `async` methods. In an asynchronous context, calls without completion resolve to `async` methods and must be awaited, in which case execution resumes when the seek ends. Provide a completion handler if you do not want to wait:

```swift
func restart() async {
    await player.seek(to: .zero)            // Waits until the seek ends.
    player.seek(to: .zero) { _ in }         // Returns immediately.
}
```

### General advice

- Refer to the Human Interface Guidelines for best practices on integrating [audio](https://developer.apple.com/design/human-interface-guidelines/playing-audio) and [video](https://developer.apple.com/design/human-interface-guidelines/playing-video) experiences within your app.
- Supporting [multi-window](https://developer.apple.com/documentation/uikit/specifying-the-scenes-your-app-supports) experiences in video playback apps is generally a challenge (audio session management and Picture in Picture support). It is therefore generally recommended to set `UIApplicationSupportsMultipleScenes` to `NO`.

### Featured

@Links(visualStyle: detailedGrid) {
    - <doc:playback-article>
    - <doc:user-interface-article>
    - <doc:metadata-article>
    - <doc:tracking-article>
    - <doc:metrics-article>
    - <doc:google-cast-article>
    - <doc:state-observation-article>
    - <doc:optimization-article>
}

### Asset Resource Loading

@Links(visualStyle: detailedGrid) {
    - <doc:asset-resource-loading-article>
    - <doc:fairplay-streaming-article>
}

### System Integration

@Links(visualStyle: detailedGrid) {
    - <doc:airplay-article>
    - <doc:control-center-article>
    - <doc:picture-in-picture-article>
    - <doc:downloads-article>
}

## Topics

### Essentials

- <doc:playback-article>
- <doc:playback-speed-article>
- <doc:state-observation-article>
- <doc:subtitles-and-alternative-audio-tracks-article>
- <doc:google-cast-article>

- ``Asset``
- ``MediaSelectionOption``
- ``MediaSelectionPreference``
- ``MediaType``
- ``NavigationMode``
- ``PlaybackState``
- ``Player``
- ``PlayerConfiguration``
- ``PlayerItem``
- ``PlayerLimits``
- ``PlayerProperties``
- ``Position``
- ``RepeatMode``
- ``SeekBehavior``
- ``Skip``
- ``StreamType``

### Metadata

- <doc:metadata-article>

- ``Chapter``
- ``EpisodeInformation``
- ``ImageSource``
- ``PlayerMetadata``
- ``TimeRange``

### System Integration

- <doc:airplay-article>
- <doc:control-center-article>
- <doc:picture-in-picture-article>

- ``PictureInPicture``
- ``PictureInPictureButton``
- ``PictureInPictureDelegate``
- ``PictureInPicturePersistable``
- ``RoutePickerButton``
- ``RoutePickerView``

### Content Loading

- <doc:fairplay-streaming-article>
- <doc:asset-resource-loading-article>

- ``Asset``
- ``AssetLoader``
- ``AsyncAssetLoader``
- ``PlaybackConfiguration``
- ``PlayerItem``

### Downloads

- <doc:downloads-article>

- ``AssetDownloadStore``
- ``Download``
- ``DownloadConfiguration``
- ``DownloadMediaSelectionPreference``
- ``DownloadRecord``
- ``DownloadSize``
- ``DownloadState``
- ``Downloader``

### URL-Based Content

- ``URLAssetDownloadStoreProvider``
- ``URLAssetLoaderProvider``
- ``URLDownloader``
- ``URLEmptyAssetProvider``
- ``URLInput``

### Tracking

- <doc:tracking-article>

- ``PlayerItemTracker``
- ``TrackerAdapter``
- ``TrackerProperties``
- ``TrackingBehavior``

### Metrics

- <doc:metrics-article>

- ``Metrics``
- ``MetricsCollector``
- ``MetricEvent``
- ``MetricsValues``

### User Interface

- <doc:user-interface-article>
- <doc:creating-basic-user-interface>
- <doc:optimization-article>

- ``LayoutInfo``
- ``LazyImage``
- ``LazyUIImage(source:)``
- ``ProgressTracker``
- ``SettingsUpdate``
- ``SkipTracker``
- ``SystemVideoView``
- ``VideoView``
- ``Viewport``
- ``VisibilityTracker``

### Monoscopic Video Support

- ``SCNQuaternionForAttitude(_:)``
- ``SCNQuaternionRotate(_:_:_:)``
- ``SCNQuaternionWithAngleAndAxis(_:_:_:_:)``

### Actions and Menus

- ``Button``
- ``InlinePicker``
- ``Menu``
- ``Option``
- ``Picker``
- ``Section``
- ``Toggle``

### Domain-Specific Language

- ``ButtonInContextualActions``
- ``ButtonInInfoViewActions``
- ``ButtonInMenu``
- ``ButtonInSection``
- ``ButtonInTransportBar``
- ``ContextualActionsBody``
- ``ContextualActionsBodyNotSupported``
- ``ContextualActionsContent``
- ``ContextualActionsContentBuilder``
- ``ContextualActionsElement``
- ``InfoViewActionsBody``
- ``InfoViewActionsBodyNotSupported``
- ``InfoViewActionsContent``
- ``InfoViewActionsContentBuilder``
- ``InfoViewActionsElement``
- ``InfoViewTabsContent``
- ``InfoViewTabsContentBuilder``
- ``InlinePicker``
- ``InlinePickerBody``
- ``InlinePickerBodyNotSupported``
- ``InlinePickerContent``
- ``InlinePickerContentBuilder``
- ``InlinePickerElement``
- ``InlinePickerInMenu``
- ``MenuBody``
- ``MenuBodyNotSupported``
- ``MenuContent``
- ``MenuContentBuilder``
- ``MenuElement``
- ``MenuInMenu``
- ``MenuInSection``
- ``MenuInTransportBar``
- ``OptionInInlinePicker``
- ``OptionInPicker``
- ``OptionInPickerSection``
- ``PickerBody``
- ``PickerContent``
- ``PickerContentBuilder``
- ``PickerElement``
- ``PickerBodyNotSupported``
- ``PickerInMenu``
- ``PickerInSection``
- ``PickerInTransportBar``
- ``PickerSectionBody``
- ``PickerSectionBodyNotSupported``
- ``PickerSectionContent``
- ``PickerSectionContentBuilder``
- ``PickerSectionElement``
- ``SectionBody``
- ``SectionBodyNotSupported``
- ``SectionContent``
- ``SectionContentBuilder``
- ``SectionInMenu``
- ``SectionInPicker``
- ``SectionElement``
- ``Tab``
- ``ToggleInMenu``
- ``ToggleInSection``
- ``ToggleInTransportBar``
- ``TransportBarBody``
- ``TransportBarBodyNotSupported``
- ``TransportBarContent``
- ``TransportBarContentBuilder``
- ``TransportBarElement``

### Technical Notes

- <doc:stream-encoding-and-packaging-advice-article>
