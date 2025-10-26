/*
 GamiStreamSnag - A beautiful UI wrapper for the yt-dlp command line tool
 Copyright (C) 2025 Bradley Andrew Marques

 This program is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 This program is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import Foundation

public struct FormatDTO: Decodable, Sendable {
    // MARK: 8-byte numerics 
    public let filesize: UInt64?
    public let filesizeApprox: UInt64?

    // MARK: 4-byte numerics 
    public let abr: Float?
    public let asr: UInt32?
    public let fps: Float?
    public let tbr: Float?
    public let vbr: Float?

    // MARK: 2-byte numerics 
    public let height: UInt16?
    public let width: UInt16?

    // MARK: 1-byte numerics 
    public let audioChannels: UInt8?

    // MARK: Strings 
    public let url: String
    public let acodec: String?
    public let container: String?
    public let ext: String?
    public let format: String?
    public let formatId: String?
    public let formatNote: String?
    public let manifestURL: String?
    public let playerURL: String?
    public let streamProtocol: StreamProtocol?
    public let resolution: String?
    public let vcodec: String?
    public let aspectRatio: Double?

    // MARK: CodingKeys 
    private enum CodingKeys: String, CodingKey {
        case filesize
        case filesizeApprox = "filesize_approx"

        case abr
        case asr
        case fps
        case tbr
        case vbr

        case height
        case width

        case audioChannels = "audio_channels"

        case acodec
        case container
        case ext
        case format
        case formatId = "format_id"
        case formatNote = "format_note"
        case manifestURL = "manifest_url"
        case playerURL = "player_url"
        case streamProtocol = "protocol"
        case resolution
        case url
        case vcodec
        case aspectRatio = "aspect_ratio"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        // 8-byte numerics
        self.filesize       = try container.decodeIfPresent(UInt64.self, forKey: .filesize)
        self.filesizeApprox = try container.decodeIfPresent(UInt64.self, forKey: .filesizeApprox)

        // 4-byte numerics
        self.abr = try container.decodeIfPresent(Float.self, forKey: .abr)
        self.asr = try container.decodeIfPresent(UInt32.self, forKey: .asr)
        self.fps = try container.decodeIfPresent(Float.self, forKey: .fps)
        self.tbr = try container.decodeIfPresent(Float.self, forKey: .tbr)
        self.vbr = try container.decodeIfPresent(Float.self, forKey: .vbr)

        // 2-byte numerics
        self.height = try container.decodeIfPresent(UInt16.self, forKey: .height)
        self.width  = try container.decodeIfPresent(UInt16.self, forKey: .width)

        // 1-byte numerics
        self.audioChannels = try container.decodeIfPresent(UInt8.self, forKey: .audioChannels)

        // Strings
        self.url            = try container.decode(String.self, forKey: .url)
        self.acodec         = try container.decodeIfPresent(String.self, forKey: .acodec)
        self.container      = try container.decodeIfPresent(String.self, forKey: .container)
        self.ext            = try container.decodeIfPresent(String.self, forKey: .ext)
        self.format         = try container.decodeIfPresent(String.self, forKey: .format)
        self.formatId       = try container.decodeIfPresent(String.self, forKey: .formatId)
        self.formatNote     = try container.decodeIfPresent(String.self, forKey: .formatNote)
        self.manifestURL    = try container.decodeIfPresent(String.self, forKey: .manifestURL)
        self.playerURL      = try container.decodeIfPresent(String.self, forKey: .playerURL)
        self.streamProtocol = try container.decodeIfPresent(StreamProtocol.self, forKey: .streamProtocol)
        self.resolution     = try container.decodeIfPresent(String.self, forKey: .resolution)
        self.vcodec         = try container.decodeIfPresent(String.self, forKey: .vcodec)

        // Double 
        self.aspectRatio  = try container.decodeIfPresent(Double.self, forKey: .aspectRatio)
    }
}
