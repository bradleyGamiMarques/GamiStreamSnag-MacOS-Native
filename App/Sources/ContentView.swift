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

import SwiftUI

struct ContentView: View {
    @State private var urlString: String = ""
    @FocusState private var urlFieldFocused: Bool

    @State private var isFetching = false
    @State private var fetchError: String?
    @State private var lastJSONPreview: String?

    private enum URLValidation {
        case empty
        case valid(URL)
        case invalid(String)
    }

    private var validation: URLValidation {
        let trimmed = urlString.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return .empty }
        guard let url = URL(string: trimmed),
              let scheme = url.scheme?.lowercased(),
              ["http", "https"].contains(scheme),
              url.host != nil
        else {
            return .invalid("Enter a full URL that starts with http:// or https://")
        }
        return .valid(url)
    }

    private var isValid: Bool {
        if case .valid = validation {
            return true
        }
        return false
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("GamiStreamSnag")
                .font(.largeTitle.bold())

            VStack(alignment: .leading, spacing: 8) {
                Text("Video page URL")
                    .font(.headline)

                TextField("Paste a video page URL", text: $urlString)
                    .textFieldStyle(.roundedBorder)
                    .focused($urlFieldFocused)
                    .onSubmit(handleContinue)
                    .submitLabel(.go)
                    .disableAutocorrection(true)
                    .onAppear { urlFieldFocused = true }

                switch validation {
                case let .invalid(message):
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.red)
                default:
                    EmptyView()
                }
            }

            HStack(spacing: 12) {
                Button(isFetching ? "Fetching…" : "Continue", action: handleContinue)
                    .buttonStyle(.borderedProminent)
                    .disabled(!isValid || isFetching)
                Button("Clear") {
                    urlString = ""
                    urlFieldFocused = true
                }
                .buttonStyle(.bordered)
            }
            if isFetching {
                HStack(spacing: 8) {
                    ProgressView()
                    Text("Getting JSON from yt-dlp…")
                        .foregroundStyle(.secondary)
                }
            }
            if let fetchError {
                Text(fetchError)
                    .foregroundStyle(.red)
                    .font(.callout)
                    .textSelection(.enabled)
            }

            if let preview = lastJSONPreview {
                VStack(alignment: .leading, spacing: 6) {
                    Text("JSON (preview)")
                        .font(.headline)
                    ScrollView {
                        Text(preview)
                            .font(.system(.body, design: .monospaced))
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxHeight: 200)
                }
            }
        }
        .padding()
        .frame(minWidth: 520, minHeight: 220)
    }

    private func handleContinue() {
        guard case let .valid(url) = validation else { return }
        fetchError = nil
        lastJSONPreview = nil
        isFetching = true

        Task.detached {
            do {
                let data = try YtDlpClient().fetchJSON(for: url)
                // For now, show a small preview in the UI and print the full blob.
                let fullJSON = String(data: data, encoding: .utf8) ?? "<non-utf8>"
                let preview = fullJSON.prefix(4000) // keep UI responsive

                print("=== yt-dlp JSON START ===")
                print(fullJSON)
                print("=== yt-dlp JSON END ===")

                await MainActor.run {
                    self.lastJSONPreview = String(preview)
                    self.isFetching = false
                }
            } catch {
                await MainActor.run {
                    self.fetchError = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
                    self.isFetching = false
                }
            }
        }
    }
}
