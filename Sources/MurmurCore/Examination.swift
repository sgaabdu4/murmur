import Foundation

/// Puts right ordinary words that only make sense as something else when a doctor describes an examination, such as "attention tremor" for intention tremor.
enum Examination {
    private static let hints = [
        "limb", "tremor", "reflex", "nerve", "dermatome", "bilateral", "plantar", "ankle", "palpable", "tender", "abdom", "murmur", "rigidity", "tone", "power", "gait", "gate", "romberg",
        "clubbed", "calf", "pulse", "spider", "palmer", "blunted", "thumb", "ataxia", "going", "weakness", "light touch", "pinprick", "speech", "organomegaly",
    ]

    static func fix(_ text: String) -> String {
        let small = text.lowercased()
        guard hints.contains(where: small.contains) else { return text }
        func about(_ words: String...) -> Bool { words.contains(where: small.contains) }
        var text = text
        func put(_ heard: Regex<(Substring, Substring)>, _ meant: String) {
            text = text.replacing(heard) { found in
                found.1.first?.isUppercase == true ? meant.prefix(1).uppercased() + meant.dropFirst() : meant
            }
        }
        func put(after heard: Regex<(Substring, Substring, Substring)>, _ meant: String) {
            text = text.replacing(heard) { found in found.1 + (found.2.first?.isUppercase == true ? meant.prefix(1).uppercased() + meant.dropFirst() : meant) }
        }
        if about("plant") {
            put(/(?i)\b(plant(?:er)?s?(?: is| are)?|plantar is) (?=(?:(?:was|were|are|is|both|bilaterally) )*(?:down|up|done) ?going\b)/, "plantars ")
            put(after: /(?i)\b((?:going|left|right) )(planters?)\b/, "plantar")
        }
        if about("plantar") { put(/(?i)\b((?:down|done) going)\b/, "downgoing"); put(/(?i)\b(up going)\b/, "upgoing") }
        if about("cessation"), !about("smok", "tobacco", "nicotine", "alcohol", "drinking") {
            put(/(?i)\b(cessation)(?= (?:(?:was|is|were|to) )?(?:(?:otherwise|also|grossly|slightly|mildly) )?(?:intact|reduced|impaired|normal|preserved|absent|diminished|along|light touch|pinprick)\b)/, "sensation")
            put(after: /(?i)\b(impairment of |impaired |reduced |loss of |normal |altered )(cessation)\b/, "sensation")
        }
        if about("tremor") {
            put(/(?i)\b(attention tremor)\b/, "intention tremor")
            put(/(?i)\b(fast[ -]pointing)\b/, "past pointing")
            put(/(?i)\b(arresting tremor)\b/, "resting tremor")
        }
        if about("limb") { put(after: /(?i)\b(bilateral |left |right )(low limb)\b/, "lower limb") }
        if about("perception") { put(after: /(?i)\b(impaired |reduced |absent )(perception)(?= (?:at|to|up to) the (?:level|toes?|ankles?|knees?|fingers?)\b)/, "proprioception") }
        if about("fascic") { put(/(?i)\b(mal ?)(?=fasc)/, "mild ") }
        put(/(?i)\b(tandem gate)\b/, "tandem gait")
        put(/(?i)\b(federal pulses?)\b/, "pedal pulses")
        put(/(?i)\b(palmer erythem\w*)/, "palmar erythema")
        put(/(?i)\b(spider (?:navy|nevi|navi))\b/, "spider naevi")
        if about("thumb", "hand", "wasting") { put(/(?i)\b(thinner eminence)\b/, "thenar eminence") }
        if about("palpable", "abdom", "tender", "organomegaly") { put(/(?i)\b(vowel sounds)\b/, "bowel sounds") }
        put(after: /(?i)\b(her |his |their )(effect)(?= (?:was|is|remains|appeared) (?:blunted|flat|flattened|labile|restricted)\b)/, "affect")
        return text
    }
}
