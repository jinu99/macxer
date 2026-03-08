import Foundation

struct TrackInfo {
    let url: URL
    let title: String
    let artist: String
    let duration: TimeInterval     // seconds
    let sampleRate: Double
    let totalFrames: Int64
    let channelCount: Int

    var framesPerSecond: Double { sampleRate }

    init(url: URL, title: String = "", artist: String = "",
         duration: TimeInterval = 0, sampleRate: Double = 44100,
         totalFrames: Int64 = 0, channelCount: Int = 2) {
        self.url = url
        self.title = title.isEmpty ? url.deletingPathExtension().lastPathComponent : title
        self.artist = artist
        self.duration = duration
        self.sampleRate = sampleRate
        self.totalFrames = totalFrames
        self.channelCount = channelCount
    }
}
