# Breeds

Dog breeds as typed Swift data: every breed, variety, breed type, crossbreed and regional population the [Vertebrate Breed Ontology](https://github.com/monarch-initiative/vertebrate-breed-ontology) (VBO) records for dogs, with its stable VBO id, its most common name, its place in the hierarchy, how registries recognize it, its FCI number and page, its VeNom codes and its other names with their sources. Plus a Dutch layer and the suggestions a breed field in a form needs.

```swift
import Breeds

let catalog = BreedCatalog.vbo
let malinois = catalog.breed(named: "Mechelse Herder")   // Belgian Shepherd Dog, Malinois
malinois?.kind                                          // .variety
malinois?.parent.flatMap { catalog[$0] }?.fci           // 15

DutchBreeds.name(of: malinois!.id)                      // "Mechelse Herder"
BreedSuggestions.dutch().options                        // labels for a form, Dutch first
```

- `Breed`: id, name, parent, kind (`breed`, `variety`, `type`, `mixed`, `population`), recognition, FCI number and page, VeNom codes, synonyms with their sources.
- `BreedCatalog`: lookup by id or by any name (case, accents and punctuation ignored); lineage and children. VBO keeps some breeds more than once (from different registries); a shared name goes to the breed with an FCI number, then the recognized one.
- `DutchBreeds`: Dutch names and the aliases people type, each tied to exactly one VBO breed (checked by the tests).
- `BreedSuggestions`: what a form suggests: recognized breeds, their varieties and known crossbreeds, by Dutch name where there is one, with "Weet ik niet".

## Data

`Sources/Breeds/generated/vbo-data.swift` is generated from one VBO release and records which (version and the input's SHA-256). To regenerate:

```
curl -L -o .vbo/vbo-simple.obo https://raw.githubusercontent.com/monarch-initiative/vertebrate-breed-ontology/<version>/vbo-simple.obo
shasum -a 256 .vbo/vbo-simple.obo
sbm build
.build/out/Products/Release/breeds-generate .vbo/vbo-simple.obo <version> <sha256>
```

The same input gives the same file, byte for byte. Obsolete VBO terms are left out.

## Attribution

The breed data is from the **Vertebrate Breed Ontology**, Monarch Initiative, licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/): <https://github.com/monarch-initiative/vertebrate-breed-ontology>. The data here is a subset (dogs) in another format; names and sources are as VBO records them. The Dutch layer is ours.
