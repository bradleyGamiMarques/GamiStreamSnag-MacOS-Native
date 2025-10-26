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

struct YtDlpClient {
    enum YtDlpError: Error, LocalizedError {
        case executableNotFound
        case nonZeroExit(code: Int32, stderr: String)

        var errorDescription: String? {
            switch self {
            case .executableNotFound:
                return "yt-dlp executable not found. Install via Homebrew: `brew install yt-dlp`."
            case let .nonZeroExit(code, stderr):
                return "yt-dlp failed (code \(code)). \(stderr)"
            }
        }
    }

    /// Try common Homebrew paths first; fall back to PATH via /usr/bin/env.
    private func locateExecutable() -> URL? {
        let candidates = [
            "/opt/homebrew/bin/yt-dlp",
            "/usr/local/bin/yt-dlp",
        ]

        for path in candidates where FileManager.default.isExecutableFile(atPath: path) {
            return URL(fileURLWithPath: path)
        }

        // As a fallback, try /usr/bin/env yt-dlp (resolves PATH)
        if FileManager.default.isExecutableFile(atPath: "/usr/bin/env") {
            return URL(fileURLWithPath: "/usr/bin/env")
        }

        return nil
    }

    /// Fetch a single JSON info object from yt-dlp for the given URL.
    /// Uses `-J` / `--dump-single-json` to ensure a single, full JSON blob.
    func fetchJSON(for url: URL) throws -> Data {
        guard let exec = locateExecutable() else { throw YtDlpError.executableNotFound }

        let process = Process()
        let stdout = Pipe()
        let stderr = Pipe()

        if exec.lastPathComponent == "env" {
            process.executableURL = exec
            process.arguments = ["yt-dlp", "-J", "--no-warnings", url.absoluteString]
        } else {
            process.executableURL = exec
            process.arguments = ["-J", "--no-warnings", url.absoluteString]
        }

        process.standardOutput = stdout
        process.standardError = stderr

        try process.run()
        process.waitUntilExit()

        let outData = stdout.fileHandleForReading.readDataToEndOfFile()
        let errData = stderr.fileHandleForReading.readDataToEndOfFile()
        let status = process.terminationStatus

        if status != 0 {
            let err = String(data: errData, encoding: .utf8) ?? "(no stderr)"
            throw YtDlpError.nonZeroExit(code: status, stderr: err)
        }

        return outData
    }
}
