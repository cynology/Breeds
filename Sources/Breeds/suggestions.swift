import Foundation

/// What a breed field suggests: one option per breed people are likely to
/// own (recognized breeds and their varieties, and crossbreeds), shown by
/// its Dutch name where there is one, and the names that lead to each
/// option (its English name, the Dutch aliases).
public struct BreedSuggestions: Sendable {
    public struct Option: Sendable, Hashable {
        public let label: String
        public let id: Breed.ID?
    }

    public let options: [Option]
    /// Another name → the option's label.
    public let aliases: [String: String]

    /// The breeds a form suggests, plus `extra` labels without a breed
    /// ("Weet ik niet").
    public static func dutch(
        in catalog: BreedCatalog = .vbo,
        extra: [String] = ["Weet ik niet"]
    ) -> BreedSuggestions {
        let dutch = Dictionary(DutchBreeds.resolved(in: catalog).map { ($0.breed.id, $0.entry) }, uniquingKeysWith: { first, _ in first })
        let shown = catalog.all.filter { breed in
            if dutch[breed.id] != nil { return true }
            switch breed.kind {
            case .breed, .variety:
                return breed.recognition == .full || breed.recognition == .partial || breed.fci != nil
            case .mixed:
                return !breed.venom.isEmpty
            case .type, .population:
                return false
            }
        }

        var options: [Option] = []
        var aliases: [String: String] = [:]
        var labels: Set<String> = []
        for breed in shown {
            let label = dutch[breed.id]?.name ?? breed.name
            // two breeds with one name (a breed and its variety): keep the first
            guard labels.insert(BreedCatalog.key(label)).inserted else { continue }
            options.append(Option(label: label, id: breed.id))
            for alias in [breed.name] + (dutch[breed.id]?.aliases ?? []) where BreedCatalog.key(alias) != BreedCatalog.key(label) {
                aliases[alias] = aliases[alias] ?? label
            }
        }
        for label in extra {
            options.append(Option(label: label, id: nil))
        }
        options.sort { $0.label.compare($1.label, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedAscending }
        return BreedSuggestions(options: options, aliases: aliases)
    }
}
