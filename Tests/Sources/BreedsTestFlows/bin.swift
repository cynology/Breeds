import Breeds
import Foundation
import Testing

@main
enum BreedsTestCLI {
    static func main() async {
        let output = ClosureTestTextOutput { text in
            FileHandle.standardOutput.write(Data(text.utf8))
        }
        let reporter = PlainTextTestReporter(
            verbose: CommandLine.arguments.contains("--verbose"),
            output: output
        )
        let result = await TestRunner.run(BreedsTestSuite.suite, sink: reporter)
        Foundation.exit(result.isFailure ? 1 : 0)
    }
}

enum BreedsTestSuite {
    static let catalog = BreedCatalog.vbo

    static let suite = TestSuite(
        "breeds",
        title: "Breeds tests"
    ) {
        catalogSuite
        dutchSuite
        suggestionsSuite
    }

    static let catalogSuite = TestSuite(
        "catalog",
        title: "The VBO dogs: one release, every parent known, kinds as VBO has them",
        tags: ["breeds", "vbo"]
    ) {
        Test("the pinned release, decoded") {
            try Expect.equal(catalog.release.version, "v2026-11-17", "release")
            try Expect.true(catalog.release.license.hasPrefix("CC BY 4.0"), "license")
            try Expect.true(catalog.all.count > 1_400, "count: \(catalog.all.count)")
        }

        Test("ids unique, sorted; every parent is in the catalog; no cycles") {
            let ids = catalog.all.map(\.id)
            try Expect.equal(Set(ids).count, ids.count, "unique")
            try Expect.equal(ids, ids.sorted(), "sorted: the generator's order")
            for breed in catalog.all {
                if let parent = breed.parent {
                    try Expect.true(catalog[parent] != nil, "parent of \(breed.name)")
                }
                try Expect.true(catalog.lineage(of: breed.id).count < 12, "no cycle at \(breed.name)")
            }
        }

        Test("the Malinois is a variety of the Belgian Shepherd Dog, FCI 15") {
            let malinois = try Expect.notNil(catalog.breed(named: "Malinois"), "malinois")
            try Expect.equal(malinois.kind, .variety, "malinois.kind")
            let belgian = try Expect.notNil(malinois.parent.flatMap { catalog[$0] }, "malinois.parent")
            try Expect.equal(belgian.name, "Belgian Shepherd Dog", "belgian.name")
            try Expect.equal(belgian.fci, 15, "belgian.fci")
            try Expect.true(malinois.synonyms.contains { $0.name == "Mechelse Herder" }, "a Dutch name in VBO itself")
        }

        Test("crossbreeds sit under Mixed Breed; country populations under their breed") {
            let labradoodle = try Expect.notNil(catalog.breed(named: "Labradoodle"), "labradoodle")
            try Expect.equal(labradoodle.kind, .mixed, "labradoodle.kind")
            let populations = Set(catalog.all.filter { $0.kind == .population }.map(\.id))
            try Expect.true(!populations.isEmpty, "populations")
            try Expect.true(BreedSuggestions.dutch().options.allSatisfy { $0.id.map { !populations.contains($0) } ?? true }, "populations are never suggested")
        }

        Test("names match whatever the case, accents and punctuation") {
            try Expect.equal(BreedCatalog.key("Bichon Frisé (Dog)"), "bichon frise", "key")
            try Expect.equal(catalog.breed(named: "English Bulldog")?.fci, 149, "a shared name goes to the FCI breed")
            try Expect.equal(catalog.breed(named: "labrador-retriever")?.name, "Labrador Retriever", "loose match")
        }
    }

    static let dutchSuite = TestSuite(
        "dutch",
        title: "Every Dutch entry finds exactly one breed; names and aliases lead one way",
        tags: ["breeds", "dutch"]
    ) {
        Test("every entry finds exactly one breed") {
            let missing = DutchBreeds.entries.filter { catalog.breed(named: $0.match) == nil }
            try Expect.equal(missing.map { "\($0.match) (\(catalog.breeds(named: $0.match).count) found)" }, [], "unresolved")
        }

        Test("one entry per breed; Dutch names and aliases unique") {
            let resolved = DutchBreeds.resolved()
            try Expect.equal(Set(resolved.map(\.breed.id)).count, resolved.count, "one entry per breed")
            let names = DutchBreeds.entries.flatMap { [$0.name] + $0.aliases }.map(BreedCatalog.key)
            let doubled = Dictionary(grouping: names, by: { $0 }).filter { $0.value.count > 1 }.keys.sorted()
            try Expect.equal(doubled, [], "a name or alias used twice")
        }
    }

    static let suggestionsSuite = TestSuite(
        "suggestions",
        title: "The form's suggestions: Dutch names first, the old list still found",
        tags: ["breeds", "forms"]
    ) {
        Test("Dutch labels, English names as aliases, labels unique") {
            let suggestions = BreedSuggestions.dutch()
            let labels = suggestions.options.map(\.label)
            try Expect.equal(Set(labels.map(BreedCatalog.key)).count, labels.count, "labels unique")
            try Expect.true(labels.contains("Mechelse Herder") && labels.contains("Kruising") && labels.contains("Weet ik niet"), "dutch labels")
            try Expect.equal(suggestions.aliases["German Shepherd Dog"], "Duitse Herder", "english alias")
            try Expect.equal(suggestions.aliases["Mechelaar"], "Mechelse Herder", "dutch alias")
            try Expect.true(suggestions.aliases.values.allSatisfy { labels.contains($0) }, "every alias leads to an option")
        }

        Test("the old form list: how much of it the suggestions still find") {
            let suggestions = BreedSuggestions.dutch()
            let known = Set(suggestions.options.map { BreedCatalog.key($0.label) } + suggestions.aliases.keys.map(BreedCatalog.key))
            let lost = LegacyNames.all.filter { name in
                !known.contains(BreedCatalog.key(name)) && catalog.breed(named: name).map { breed in
                    suggestions.options.contains { $0.id == breed.id }
                } != true
            }
            // reported, not failed: some old names are AKC-only breeds VBO files differently
            print("old list: \(LegacyNames.all.count - lost.count) of \(LegacyNames.all.count) found; not found: \(lost.joined(separator: ", "))")
            try Expect.true(lost.count < LegacyNames.all.count / 5, "most of the old list is found (\(lost.count) lost)")
        }
    }
}
