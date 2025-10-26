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

public enum StreamProtocol: UInt8, Sendable, Codable, Equatable, CaseIterable {
    case f4m
    case http
    case https
    case httpDashSegments
    case ism
    case mms
    case m3u8
    case m3u8Native
    case rtsp
    case rtmp
    case rtmpe
    case unknown

    // Normalize common spellings from JSON
    private static func normalize(str: String) -> String {
        str.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        switch Self.normalize(str: raw) {
        case "f4m": self = .f4m
        case "http": self = .http
        case "https": self = .https
        case "http_dash_segments": self = .httpDashSegments
        case "ism": self = .ism
        case "mms": self = .mms
        case "m3u8": self = .m3u8
        case "m3u8_native": self = .m3u8Native
        case "rtsp": self = .rtsp
        case "rtmp": self = .rtmp
        case "rtmpe": self = .rtmpe
        default: self = .unknown
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        let out: String = {
            switch self {
            case .f4m: return "f4m"
            case .http: return "http"
            case .https: return "https"
            case .httpDashSegments: return "http_dash_segments"
            case .ism: return "ism"
            case .mms: return "mms"
            case .m3u8: return "m3u8"
            case .m3u8Native: return "m3u8_native"
            case .rtsp: return "rtsp"
            case .rtmp: return "rtmp"
            case .rtmpe: return "rtmpe"
            case .unknown: return "unknown"
            }
        }()
        try container.encode(out)
    }
}
