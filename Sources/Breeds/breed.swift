import Foundation

/// One dog breed, variety, breed type, crossbreed or regional population,
/// as the Vertebrate Breed Ontology (VBO) records it: its stable VBO id,
/// its most common (English) name, where it sits in the hierarchy, how
/// registries recognize it, its FCI number, its VeNom codes (veterinary
/// records) and its other names with their sources.
public struct Breed: Sendable, Hashable, Identifiable, Codable {
    /// A VBO id: `VBO:0200147`.
    public struct ID: RawRepresentable, Sendable, Hashable, Codable, Comparable, ExpressibleByStringLiteral, CustomStringConvertible {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }

        public init(stringLiteral value: String) {
            self.rawValue = value
        }

        public init(from decoder: Decoder) throws {
            rawValue = try decoder.singleValueContainer().decode(String.self)
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(rawValue)
        }

        public static func < (lhs: ID, rhs: ID) -> Bool {
            lhs.rawValue < rhs.rawValue
        }

        public var description: String { rawValue }

        /// Its page: `https://purl.obolibrary.org/obo/VBO_0200147`.
        public var url: URL? {
            URL(string: "https://purl.obolibrary.org/obo/" + rawValue.replacingOccurrences(of: ":", with: "_"))
        }
    }

    public enum Kind: String, Sendable, Hashable, Codable, CaseIterable {
        /// A breed in its own right (the Labrador Retriever).
        case breed
        /// A variety of a breed (the Malinois, of the Belgian Shepherd Dog).
        case variety
        /// A type grouping breeds, not a breed itself (Shepherd Dog,
        /// Terrier): what a veterinary record says when it knows no more.
        case type
        /// A crossbreed or mixed breed (Labradoodle, Mixed Breed).
        case mixed
        /// A breed as one country reports it to the FAO (DAD-IS): the same
        /// dog as its breed, kept apart for population statistics.
        case population
    }

    /// How breed registries recognize it, as VBO sums it up.
    public enum Recognition: String, Sendable, Hashable, Codable, CaseIterable {
        case full
        case partial
        case none
    }

    /// Another name, and where it is used (sources by host:
    /// `fci.be`, `akc.org`, `venomcoding.org`).
    public struct Synonym: Sendable, Hashable, Codable {
        public let name: String
        public let sources: [String]

        public init(name: String, sources: [String]) {
            self.name = name
            self.sources = sources
        }
    }

    public let id: ID
    public let name: String
    /// The breed or type it falls under; nil directly under "dog breed".
    public let parent: ID?
    public let kind: Kind
    public let recognition: Recognition?
    /// Its number in the FCI nomenclature (varieties share their breed's).
    public let fci: Int?
    /// Its page in the FCI nomenclature, as VBO cites it.
    public let fciPage: String?
    public let venom: [Int]
    public let synonyms: [Synonym]

    public init(
        id: ID,
        name: String,
        parent: ID?,
        kind: Kind,
        recognition: Recognition?,
        fci: Int?,
        fciPage: String?,
        venom: [Int],
        synonyms: [Synonym]
    ) {
        self.id = id
        self.name = name
        self.parent = parent
        self.kind = kind
        self.recognition = recognition
        self.fci = fci
        self.fciPage = fciPage
        self.venom = venom
        self.synonyms = synonyms
    }

    /// Every name it goes by: its own first.
    public var names: [String] {
        [name] + synonyms.map(\.name)
    }
}
