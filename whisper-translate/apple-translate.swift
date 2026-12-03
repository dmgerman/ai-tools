// apple-translate: translate lines with macOS's Translation framework, on device.
//
//     apple-translate FROM TO
//
// Reads one text per line on stdin and writes its translation on one line
// of stdout, or "ERROR: why".  It keeps running, so the model is loaded
// once: whisper-translate starts it and sends it each English phrase.
// The language pair must be installed (System Settings > General >
// Language & Region > Translation Languages); this tool can't download it.

import Foundation
import Translation

let arguments = CommandLine.arguments
guard arguments.count == 3 else {
    FileHandle.standardError.write("usage: apple-translate FROM TO\n".data(using: .utf8)!)
    exit(2)
}
let source = Locale.Language(identifier: arguments[1])
let target = Locale.Language(identifier: arguments[2])

let status = await LanguageAvailability().status(from: source, to: target)
guard status == .installed else {
    print("ERROR: \(arguments[1]) to \(arguments[2]) is not installed (\(status)); "
          + "add it in System Settings > General > Language & Region > Translation Languages")
    exit(1)
}

let session = TranslationSession(installedSource: source, target: target)
setvbuf(stdout, nil, _IOLBF, 0)
while let line = readLine() {
    do {
        let response = try await session.translate(line)
        print(response.targetText.replacingOccurrences(of: "\n", with: " "))
    } catch {
        print("ERROR: \(error.localizedDescription)")
    }
}
