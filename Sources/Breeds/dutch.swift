import Foundation

/// The breeds in Dutch: the names Dutch owners and registries use
/// ("Mechelse Herder"), each tied to one VBO breed by its English name, and
/// the other names people type. Written by hand; a test checks that every
/// entry finds exactly one breed.
public enum DutchBreeds {
    public struct Entry: Sendable, Hashable {
        /// A name VBO knows for exactly one breed (usually its English name).
        public let match: String
        /// How it is called in Dutch.
        public let name: String
        /// Other names people type for it.
        public let aliases: [String]

        public init(
            _ match: String,
            _ name: String,
            aliases: [String] = []
        ) {
            self.match = match
            self.name = name
            self.aliases = aliases
        }
    }

    public static let entries: [Entry] = [
        // shepherds and herders
        .init("Belgian Shepherd Dog, Malinois", "Mechelse Herder", aliases: ["Malinois", "Mechelaar", "Mechelse"]),
        .init("Belgian Shepherd Dog, Groenendael", "Groenendaeler", aliases: ["Groenendael"]),
        .init("Belgian Shepherd Dog, Tervueren", "Tervuerense Herder", aliases: ["Tervuren", "Tervuerense"]),
        .init("Belgian Shepherd Dog, Laekenois", "Laekense Herder", aliases: ["Laekenois"]),
        .init("Belgian Shepherd Dog", "Belgische Herder", aliases: ["Belgische Herdershond"]),
        .init("German Shepherd Dog", "Duitse Herder", aliases: ["Duitse Herdershond", "Herder"]),
        .init("Dutch Shepherd", "Hollandse Herder", aliases: ["Hollandse Herdershond"]),
        .init("Australian Shepherd", "Australian Shepherd", aliases: ["Australische Herder", "Aussie"]),
        .init("Border Collie", "Border Collie"),
        .init("Rough Collie", "Collie Langhaar", aliases: ["Schotse Herder", "Schotse Collie", "Collie"]),
        .init("Shetland Sheepdog", "Shetland Sheepdog", aliases: ["Sheltie"]),
        .init("Australian Cattle Dog", "Australian Cattle Dog", aliases: ["Australische Veedrijvershond"]),
        .init("Schapendoes", "Schapendoes", aliases: ["Nederlandse Schapendoes"]),
        .init("Saarloos Wolfdog", "Saarlooswolfhond", aliases: ["Saarloos"]),
        .init("Berger Blanc Suisse", "Witte Herder", aliases: ["Zwitserse Witte Herder"]),
        // Dutch breeds
        .init("Kooiker Dog", "Kooikerhondje", aliases: ["Nederlands Kooikerhondje", "Kooiker"]),
        .init("Stabyhoun", "Stabyhoun", aliases: ["Friese Stabij", "Stabij"]),
        .init("Wetterhoun", "Wetterhoun", aliases: ["Friese Waterhond"]),
        .init("Drentsche Patrijshond", "Drentsche Patrijshond", aliases: ["Drent", "Drentse Patrijs"]),
        .init("Dutch Smoushond", "Hollandse Smoushond", aliases: ["Smoushond"]),
        .init("Markiesje", "Markiesje"),
        // retrievers, pointers, spaniels
        .init("Labrador Retriever", "Labrador Retriever", aliases: ["Labrador"]),
        .init("Golden Retriever", "Golden Retriever", aliases: ["Golden"]),
        .init("Flat-coated Retriever", "Flatcoated Retriever", aliases: ["Flatcoat"]),
        .init("Nova Scotia Duck Tolling Retriever", "Nova Scotia Duck Tolling Retriever", aliases: ["Toller"]),
        .init("German Short-haired Pointing Dog", "Duitse Staande Hond Korthaar", aliases: ["Duitse Staande", "Korthaar"]),
        .init("Weimaraner", "Weimaraner"),
        .init("Hungarian Short-haired Pointer (Vizsla)", "Hongaarse Vizsla", aliases: ["Vizsla"]),
        .init("English Cocker Spaniel", "Engelse Cocker Spaniël", aliases: ["Cocker Spaniel", "Cocker"]),
        .init("English Springer Spaniel", "Engelse Springer Spaniël", aliases: ["Springer Spaniel"]),
        .init("Cavalier King Charles Spaniel", "Cavalier King Charles Spaniël", aliases: ["Cavalier"]),
        // working and guarding
        .init("Rottweiler", "Rottweiler"),
        .init("Dobermann", "Dobermann", aliases: ["Doberman"]),
        .init("Boxer", "Boxer", aliases: ["Duitse Boxer"]),
        .init("Great Dane", "Duitse Dog", aliases: ["Deense Dog"]),
        .init("Dogue de Bordeaux", "Bordeaux Dog", aliases: ["Bordeauxdog"]),
        .init("Italian Cane Corso", "Cane Corso", aliases: ["Cane Corso Italiano"]),
        .init("Bernese Mountain Dog", "Berner Sennenhond", aliases: ["Berner"]),
        .init("St. Bernard", "Sint-Bernard"),
        .init("Newfoundland", "Newfoundlander"),
        .init("Leonberger", "Leonberger"),
        .init("Siberian Husky", "Siberische Husky", aliases: ["Husky"]),
        .init("Alaskan Malamute", "Alaska Malamute", aliases: ["Malamute"]),
        .init("Akita", "Akita", aliases: ["Akita Inu"]),
        .init("Shiba", "Shiba", aliases: ["Shiba Inu"]),
        // terriers and bull breeds
        .init("Jack Russell Terrier", "Jack Russell Terriër", aliases: ["Jack Russell"]),
        .init("Parson Russell Terrier", "Parson Russell Terriër"),
        .init("Yorkshire Terrier", "Yorkshire Terriër", aliases: ["Yorkie"]),
        .init("Staffordshire Bull Terrier", "Staffordshire Bull Terriër", aliases: ["Stafford", "Staffy"]),
        .init("American Staffordshire Terrier", "American Staffordshire Terriër", aliases: ["Amstaff", "Amerikaanse Staffordshire Terriër"]),
        .init("Bull Terrier", "Bullterriër"),
        .init("West Highland White Terrier", "West Highland White Terriër", aliases: ["Westie"]),
        .init("French Bulldog", "Franse Bulldog", aliases: ["Frenchie"]),
        .init("English Bulldog", "Engelse Bulldog", aliases: ["Bulldog"]),
        .init("American Bulldog", "Amerikaanse Bulldog"),
        .init("American Bully", "American Bully", aliases: ["Bully"]),
        // small and companion
        .init("Chihuahua", "Chihuahua"),
        .init("Maltese", "Maltezer"),
        .init("Pomeranian", "Pomeriaan", aliases: ["Dwergkees", "Pom"]),
        .init("Shih Tzu", "Shih Tzu"),
        .init("Dachshund", "Teckel", aliases: ["Tekkel", "Dashond"]),
        .init("Poodle", "Poedel"),
        .init("Bichon Frise", "Bichon Frisé"),
        .init("Pug", "Mopshond", aliases: ["Mops"]),
        .init("Beagle", "Beagle"),
        .init("Dalmatian", "Dalmatiër"),
        .init("Whippet", "Whippet"),
        .init("Greyhound", "Greyhound"),
        .init("Keeshond", "Keeshond", aliases: ["Wolfskees"]),
        // crossbreeds
        .init("Labradoodle", "Labradoodle"),
        .init("Australian Labradoodle", "Australian Labradoodle"),
        .init("Cockapoo", "Cockapoo"),
        .init("Mixed Breed", "Kruising", aliases: ["Mix", "Mengras", "Vuilnisbakkenras", "Kruisling"]),
    ]

    /// The entries with their breeds; entries that find none (or more than
    /// one) are left out here, and fail the tests.
    public static func resolved(
        in catalog: BreedCatalog = .vbo
    ) -> [(entry: Entry, breed: Breed)] {
        entries.compactMap { entry in
            catalog.breed(named: entry.match).map { (entry, $0) }
        }
    }

    /// The Dutch name of a breed, if it has one here.
    public static func name(
        of id: Breed.ID,
        in catalog: BreedCatalog = .vbo
    ) -> String? {
        resolved(in: catalog).first { $0.breed.id == id }?.entry.name
    }
}
