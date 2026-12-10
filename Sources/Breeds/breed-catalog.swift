import Foundation

/// The dog breeds, looked up by id or by any of their names. `vbo` is the
/// pinned VBO release (`generated/`), decoded once.
public struct BreedCatalog: Sendable {
    /// Which release the data came from, and the input's checksum.
    public struct Release: Sendable, Hashable, Codable {
        public let source: String
        public let version: String
        public let sha256: String
        public let license: String

        public init(source: String, version: String, sha256: String, license: String) {
            self.source = source
            self.version = version
            self.sha256 = sha256
            self.license = license
        }
    }

    public let release: Release
    public let all: [Breed]
    private let byID: [Breed.ID: Breed]
    private let byName: [String: [Breed.ID]]
    private let children: [Breed.ID: [Breed.ID]]

    public init(
        release: Release,
        breeds: [Breed]
    ) {
        self.release = release
        self.all = breeds
        self.byID = Dictionary(breeds.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var byName: [String: [Breed.ID]] = [:]
        var children: [Breed.ID: [Breed.ID]] = [:]
        for breed in breeds {
            for name in Set(breed.names.map(BreedCatalog.key)) where !name.isEmpty {
                byName[name, default: []].append(breed.id)
            }
            if let parent = breed.parent {
                children[parent, default: []].append(breed.id)
            }
        }
        self.byName = byName
        self.children = children
    }

    /// The pinned VBO release.
    public static let vbo: BreedCatalog = {
        struct Payload: Decodable {
            let release: Release
            let breeds: [Breed]
        }
        do {
            let payload = try JSONDecoder().decode(Payload.self, from: Data(VBOData.json.utf8))
            return BreedCatalog(release: payload.release, breeds: payload.breeds)
        } catch {
            preconditionFailure("The generated VBO data does not decode: \(error)")
        }
    }()

    public subscript(
        id: Breed.ID
    ) -> Breed? {
        byID[id]
    }

    /// Every breed one of whose names is `name` (case, accents, spacing,
    /// punctuation and a trailing "(Dog)" ignored).
    public func breeds(
        named name: String
    ) -> [Breed] {
        (byName[Self.key(name)] ?? []).compactMap { byID[$0] }
    }

    /// The one breed called `name`. VBO keeps some breeds twice (from
    /// different registries), so a shared name goes, in turn, to a breed,
    /// variety or crossbreed rather than a type or population, to the one
    /// with an FCI number, the one registries recognize, and the one whose
    /// own name it is; nil when none or still ambiguous.
    public func breed(
        named name: String
    ) -> Breed? {
        var found = breeds(named: name)
        let narrowings: [(Breed) -> Bool] = [
            { $0.kind == .breed || $0.kind == .variety || $0.kind == .mixed },
            { $0.fci != nil },
            { $0.recognition != nil },
            { BreedCatalog.key($0.name) == BreedCatalog.key(name) },
        ]
        for narrowing in narrowings where found.count > 1 {
            let narrowed = found.filter(narrowing)
            if !narrowed.isEmpty { found = narrowed }
        }
        return found.count == 1 ? found[0] : nil
    }

    public func children(
        of id: Breed.ID
    ) -> [Breed] {
        (children[id] ?? []).compactMap { byID[$0] }
    }

    /// The breed and its parents, nearest first.
    public func lineage(
        of id: Breed.ID
    ) -> [Breed] {
        var chain: [Breed] = []
        var next: Breed.ID? = id
        var seen: Set<Breed.ID> = []
        while let current = next, seen.insert(current).inserted, let breed = byID[current] {
            chain.append(breed)
            next = breed.parent
        }
        return chain
    }

    /// How names are compared: lower case, no accents, letters and digits
    /// separated by single spaces, no trailing "(dog)".
    public static func key(
        _ name: String
    ) -> String {
        var text = name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en"))
        if text.hasSuffix(" (dog)") {
            text = String(text.dropLast(6))
        }
        let words = text.split { !$0.isLetter && !$0.isNumber }
        return words.joined(separator: " ")
    }
}
