import Foundation

/// Writes American spellings the British way. Words that differ in meaning, such as license or program, are left alone.
enum British {
    private static let ourStems = [
        "arbor", "ardor", "armor", "behavior", "clamor", "color", "endeavor", "favor", "fervor", "flavor", "harbor", "honor", "humor",
        "labor", "misbehavior", "neighbor", "odor", "parlor", "rancor", "rumor", "savior", "splendor", "tumor", "valor", "vapor", "vigor",
        "discolor", "dishonor", "disfavor",
    ]
    private static let ourEndings = [
        "", "s", "ed", "ing", "ings", "ful", "fully", "able", "ably", "less", "ite", "ites", "hood", "hoods", "ly", "er", "ers", "al", "ally",
    ]
    private static let doubled = [
        "cancel", "channel", "counsel", "dial", "fuel", "initial", "label", "level", "marvel", "model", "panel", "pencil", "quarrel",
        "relabel", "remodel", "shovel", "signal", "snorkel", "spiral", "swivel", "total", "travel", "tunnel", "unravel", "refuel",
    ]
    private static let single: [String: String] = [
        "mom": "mum", "moms": "mums", "mommy": "mummy", "gray": "grey", "grays": "greys", "grayed": "greyed", "grayish": "greyish",
        "center": "centre", "centers": "centres", "centered": "centred", "centering": "centring", "theater": "theatre", "theaters": "theatres",
        "liter": "litre", "liters": "litres", "milliliter": "millilitre", "milliliters": "millilitres", "fiber": "fibre", "fibers": "fibres",
        "kilometer": "kilometre", "kilometers": "kilometres", "centimeter": "centimetre", "centimeters": "centimetres",
        "millimeter": "millimetre", "millimeters": "millimetres", "caliber": "calibre", "somber": "sombre", "meager": "meagre",
        "defense": "defence", "defenses": "defences", "offense": "offence", "offenses": "offences", "pretense": "pretence",
        "catalog": "catalogue", "catalogs": "catalogues", "analyze": "analyse", "analyzes": "analyses", "analyzed": "analysed",
        "analyzing": "analysing", "analyzer": "analyser", "paralyze": "paralyse", "paralyzed": "paralysed", "catalyze": "catalyse",
        "fulfill": "fulfil", "fulfills": "fulfils", "fulfillment": "fulfilment", "enroll": "enrol", "enrolls": "enrols", "enrollment": "enrolment",
        "installment": "instalment", "installments": "instalments", "skillful": "skilful", "skillfully": "skilfully", "willful": "wilful",
        "jewelry": "jewellery", "jeweler": "jeweller", "marvelous": "marvellous", "counselor": "counsellor", "counselors": "counsellors",
        "aluminum": "aluminium", "pajamas": "pyjamas", "cozy": "cosy", "cozier": "cosier", "skeptic": "sceptic", "skeptical": "sceptical",
        "skepticism": "scepticism", "plow": "plough", "plowed": "ploughed", "mustache": "moustache", "maneuver": "manoeuvre",
        "maneuvers": "manoeuvres", "pediatric": "paediatric", "pediatrician": "paediatrician", "anesthetic": "anaesthetic", "anemia": "anaemia",
        "diarrhea": "diarrhoea", "estrogen": "oestrogen", "leukemia": "leukaemia", "orthopedic": "orthopaedic", "gynecologist": "gynaecologist",
    ]
    private static let keepsZ: Set<String> = [
        "prize", "seize", "maize", "baize", "assize", "resize", "downsize", "upsize", "oversize", "supersize", "outsize", "capsize", "midsize", "rightsize", "undersize",
    ]

    private static let table: [String: String] = {
        var table = single
        for stem in ourStems {
            for ending in ourEndings { table[stem + ending] = String(stem.dropLast()) + "ur" + ending }
        }
        for stem in doubled {
            for ending in ["ed", "ing", "er", "ers", "ings"] { table[stem + ending] = stem + "l" + ending }
        }
        return table
    }()

    static func spell(_ text: String, leaving listed: [String]) -> String {
        let listed = Set(listed.map { $0.lowercased() })
        var lines = Line.split(text)
        for l in lines.indices {
            let tokens = lines[l].tokens
            for i in tokens.indices {
                let (base, ending) = splitPossessive(tokens[i].word)
                let key = base.lowercased()
                let opens = i == 0 || tokens[i - 1].endsSentence
                let isCapital = base.first?.isUppercase == true
                guard !listed.contains(key), !isCapital || (opens && base.dropFirst() == key.dropFirst()) || base == "Mom" else { continue }
                guard let british = table[key] ?? withS(key) else { continue }
                lines[l].tokens[i].word = (isCapital ? british.prefix(1).uppercased() + british.dropFirst() : british) + ending
            }
        }
        return Line.join(lines)
    }

    private static func withS(_ word: String) -> String? {
        for ending in ["ize", "izes", "ized", "izing", "izer", "izers", "ization", "izations", "izable"] where word.hasSuffix(ending) {
            let stem = word.dropLast(ending.count)
            guard stem.count >= 3, !keepsZ.contains(stem + "ize"), word.allSatisfy(\.isLetter) else { return nil }
            return stem + "is" + ending.dropFirst(2)
        }
        return nil
    }
}
