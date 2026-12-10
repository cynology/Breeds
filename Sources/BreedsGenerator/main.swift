import Breeds
import Foundation
import Readers
import Writers

/// `breeds-generate <vbo-simple.obo> <version> <sha256>`: the dog breeds
/// from a VBO release, written to `Sources/Breeds/generated/vbo-data.swift`.
/// The same input gives the same file, byte for byte.
///
/// Download the release named in the file's header:
/// `curl -L -o vbo-simple.obo https://raw.githubusercontent.com/monarch-initiative/vertebrate-breed-ontology/<version>/vbo-simple.obo`
/// and check it with `shasum -a 256`.

let arguments = CommandLine.arguments
guard arguments.count == 4 else {
    FileHandle.standardError.write(Data("usage: breeds-generate <vbo-simple.obo> <version> <sha256>\n".utf8))
    exit(2)
}

let input = URL(fileURLWithPath: arguments[1])
let version = arguments[2]
let sha256 = arguments[3]
let text = try TextFileReader(input).read().text

// MARK: - stanzas

struct Term: Sendable {
    var id = ""
    var name = ""
    var parent: String?
    var parentFromFAO = false
    var comment = ""
    var obsolete = false
    var recognition: String?
    var fci: Int?
    var fciPage: String?
    var venom: [Int] = []
    var mostCommon: String?
    var synonyms: [(name: String, sources: [String])] = []
}

/// The sources of a `{source="…", source="…"}` tail, by host.
func hosts(_ tail: Substring) -> [String] {
    var found: [String] = []
    var rest = tail[...]
    while let start = rest.range(of: "source=\"") {
        let after = rest[start.upperBound...]
        guard let end = after.firstIndex(of: "\"") else { break }
        let value = String(after[..<end])
        let host = URL(string: value)?.host?.replacingOccurrences(of: "www.", with: "") ?? value
        if !found.contains(host) { found.append(host) }
        rest = after[after.index(after: end)...]
    }
    return found
}

/// The first `source="…"` value of a tail.
func firstSource(_ tail: Substring) -> String? {
    guard let start = tail.range(of: "source=\"") else { return nil }
    let after = tail[start.upperBound...]
    return after.firstIndex(of: "\"").map { String(after[..<$0]) }
}

func parse(_ text: String) -> [String: Term] {
var terms: [String: Term] = [:]
for stanza in text.components(separatedBy: "\n[Term]\n").dropFirst() {
    var term = Term()
    for line in stanza.split(separator: "\n") {
        if line.hasPrefix("[") { break }
        if line.hasPrefix("id: ") {
            term.id = String(line.dropFirst(4))
        } else if line.hasPrefix("name: ") {
            term.name = String(line.dropFirst(6))
        } else if line.hasPrefix("comment: ") {
            term.comment = String(line.dropFirst(9))
        } else if line == "is_obsolete: true" {
            term.obsolete = true
        } else if line.hasPrefix("is_a: "), term.parent == nil {
            let value = line.dropFirst(6)
            term.parent = value.split(separator: " ").first.map(String.init)
            term.parentFromFAO = value.contains("fao.org/dad-is")
        } else if line.hasPrefix("property_value: breed_recognition_status ") {
            term.recognition = line.split(separator: " ").dropFirst(2).first.map(String.init)
        } else if line.hasPrefix("xref: FCI:") {
            let value = line.dropFirst(10)
            term.fci = Int(value.prefix { $0.isNumber })
            term.fciPage = firstSource(value)
        } else if line.hasPrefix("xref: VeNom:") {
            if let code = Int(line.dropFirst(12).prefix { $0.isNumber }) {
                term.venom.append(code)
            }
        } else if line.hasPrefix("synonym: \"") {
            let value = line.dropFirst(10)
            guard let end = value.firstIndex(of: "\"") else { continue }
            let name = String(value[..<end])
            let tail = value[value.index(after: end)...]
            guard tail.hasPrefix(" EXACT") else { continue }
            if tail.contains("most_common_name") {
                term.mostCommon = name
            }
            term.synonyms.append((name, hosts(tail)))
        }
    }
    if !term.id.isEmpty {
        terms[term.id] = term
    }
}
return terms
}

let terms = parse(text)

// MARK: - the dogs

let dogBreed = "VBO:0400024"
let mixedBreed = "VBO:0200902"

func ancestors(_ id: String) -> [String] {
    var chain: [String] = []
    var next = terms[id]?.parent
    while let current = next, !chain.contains(current) {
        chain.append(current)
        next = terms[current]?.parent
    }
    return chain
}

let dogs = terms.values
    .filter { !$0.obsolete && $0.id != dogBreed && ancestors($0.id).contains(dogBreed) }
let dogIDs = Set(dogs.map(\.id))
let hasChildren = Set(dogs.compactMap(\.parent))

func strip(_ name: String) -> String {
    name.hasSuffix(" (Dog)") ? String(name.dropLast(6)) : name
}

func kind(_ term: Term) -> Breed.Kind {
    if term.parentFromFAO || term.comment.contains("DAD-IS") {
        return .population
    }
    if term.id == mixedBreed || ancestors(term.id).contains(mixedBreed) {
        return .mixed
    }
    // a grouping: other dogs under it, no recognition and no FCI number of its own
    if hasChildren.contains(term.id), term.recognition == nil, term.fci == nil {
        return .type
    }
    if let parent = term.parent, let up = terms[parent], dogIDs.contains(parent),
       up.recognition != nil || up.fci != nil {
        return .variety
    }
    return .breed
}

func recognition(_ id: String?) -> Breed.Recognition? {
    switch id {
    case "VBO:0300002": return .full
    case "VBO:0300003": return .partial
    case "VBO:0300004": return .none
    default: return nil
    }
}

let breeds: [Breed] = dogs
    .map { term in
        let name = term.mostCommon ?? strip(term.name)
        let parent = term.parent.flatMap { dogIDs.contains($0) ? Breed.ID(rawValue: $0) : nil }
        var seen: Set<String> = [BreedCatalog.key(name)]
        let synonyms = term.synonyms.compactMap { synonym -> Breed.Synonym? in
            // "(…)"-only spellings and the term's own name again add nothing
            guard seen.insert(BreedCatalog.key(synonym.name)).inserted, !BreedCatalog.key(synonym.name).isEmpty else { return nil }
            return Breed.Synonym(name: synonym.name, sources: synonym.sources.sorted())
        }
        return Breed(
            id: .init(rawValue: term.id),
            name: name,
            parent: parent,
            kind: kind(term),
            recognition: recognition(term.recognition),
            fci: term.fci,
            fciPage: term.fciPage,
            venom: term.venom.sorted(),
            synonyms: synonyms.sorted { $0.name < $1.name }
        )
    }
    .sorted { $0.id < $1.id }

// MARK: - out

struct Payload: Encodable {
    let release: BreedCatalog.Release
    let breeds: [Breed]
}

let encoder = JSONEncoder()
encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
let payload = Payload(
    release: .init(
        source: "https://github.com/monarch-initiative/vertebrate-breed-ontology",
        version: version,
        sha256: sha256,
        license: "CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/)"
    ),
    breeds: breeds
)
let json = String(decoding: try encoder.encode(payload), as: UTF8.self)

let swift = """
// Generated by `breeds-generate` from the Vertebrate Breed Ontology,
// release \(version) (vbo-simple.obo, sha256 \(sha256)).
// VBO: Monarch Initiative, CC BY 4.0. Do not edit: regenerate.

enum VBOData {
    static let json = #\"\"\"
\(json)
\"\"\"#
}

"""

let output = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
    .appendingPathComponent("Sources/Breeds/generated/vbo-data.swift")
try FileWriter(output).write(swift, options: .overwriteWithoutBackup)

let counts = Dictionary(grouping: breeds, by: \.kind).mapValues(\.count)
print("\(breeds.count) dogs: " + Breed.Kind.allCases.map { "\(counts[$0] ?? 0) \($0.rawValue)" }.joined(separator: ", "))
