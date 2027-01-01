import Foundation
import Synchronization
import Testing

@testable import MurmurCore

private let everyday: Set<String> = [
    "cloud", "there", "their", "tail", "scale", "code", "codecs", "vessel", "the", "is", "meeting", "form", "from",
]
private func isEveryday(_ word: String) -> Bool { everyday.contains(word.lowercased()) }

@Test(arguments: [
    ("Um, I think we should go.", "I think we should go."),
    ("I think, um, we should go.", "I think we should go."),
    ("So uh the the plan is ready.", "So the plan is ready."),
    ("I want it, you know, done.", "I want it, done."),
    ("You know, I like it.", "I like it."),
    ("Do you know what I mean?", "Do you know what I mean?"),
    ("I mean it.", "I mean it."),
    ("It is like a boat.", "It is like a boat."),
    ("That is done, um.", "That is done."),
    ("He had had enough.", "He had had enough."),
    ("Call 5 5 5.", "Call 5 5 5."),
    ("Take her to the ER now.", "Take her to the ER now."),
    ("Uh-huh, yes.", "Uh-huh, yes."),
    ("Um.", ""),
    ("Hmm, uh, okay then.", "Okay then."),
    ("Views call services, services call the core.", "Views call services, services call the core."),
    ("I, I think so.", "I think so."),
    ("It's not. It's not. I'm editing a word.", "It's not. I'm editing a word."),
    ("It said it's not, it's not.", "It said it's not."),
    ("It's not. It's never been.", "It's not. It's never been."),
    ("I basically kind of agree.", "I basically kind of agree."),
])
func fillers(_ said: String, _ wanted: String) { #expect(Fillers.clean(said) == wanted) }

@Test(arguments: [
    ("I asked cloud to fix it.", "I asked Claude to fix it."),
    ("Open cloud code.", "Open Claude Code."),
    ("Claude Code, please.", "Claude Code, please."),
    ("Claudopus wrote it.", "Claude Opus wrote it."),
    ("Our clawed storage bill went up.", "Our cloud storage bill went up."),
    ("A blood clot is bad.", "A blood clot is bad."),
    ("The Cloud Code app is open.", "The Claude Code app is open."),
    ("Cloud is writing the tests.", "Claude is writing the tests."),
    ("Cloud's answer was good.", "Claude's answer was good."),
    ("I use cloud and Codex.", "I use Claude and Codex."),
    ("Ask clawed to check.", "Ask Claude to check."),
    ("Cloud Opus is fast.", "Claude Opus is fast."),
    ("Save it in the cloud.", "Save it in the cloud."),
    ("Our cloud costs went up.", "Our cloud costs went up."),
    ("We use cloud storage.", "We use cloud storage."),
    ("I use Google Cloud for that.", "I use Google Cloud for that."),
    ("Google Claude is down.", "Google Cloud is down."),
    ("Put it in the Claude.", "Put it in the cloud."),
    ("Use Claude storage for files.", "Use cloud storage for files."),
    ("There was a cloud in the sky.", "There was a cloud in the sky."),
    ("A dark cloud is coming.", "A dark cloud is coming."),
    ("Move it to cloud servers.", "Move it to cloud servers."),
    ("The Claude API is good.", "The Claude API is good."),
    ("The cloud is down.", "The cloud is down."),
    ("The cat clawed the sofa.", "The cat clawed the sofa."),
    ("Every cloud has a silver lining.", "Every cloud has a silver lining."),
    ("I told Claude about the cloud.", "I told Claude about the cloud."),
    ("I used all the resets of my three cloud subscriptions.", "I used all the resets of my 3 Claude subscriptions."),
    ("My cloud limits reset on Friday.", "My Claude limits reset on Friday."),
    ("Our Google Cloud subscription ends soon.", "Our Google Cloud subscription ends soon."),
    ("We compared every cloud subscription.", "We compared every cloud subscription."),
])
func claudeOrCloud(_ heard: String, _ wanted: String) {
    #expect(WordBook(words: ["Claude"]).apply(to: heard, isEverydayWord: isEveryday) == wanted)
}

@Test(arguments: [
    ("Let's do it on hello at brightbakery dot in.", "Let's do it on hello@brightbakery.in."),
    ("Send it to Sam at example dot com and call me.", "Send it to sam@example.com and call me."),
    ("Email me at jo dot smith at example dot co dot uk.", "Email me at jo.smith@example.co.uk."),
    ("It's sam underscore lee 22 at example dot com, I think.", "It's sam_lee22@example.com, I think."),
    ("Write to hello at bright bakery dot com.", "Write to hello@brightbakery.com."),
    ("Write to hello at the rate brightbakery dot in.", "Write to hello@brightbakery.in."),
    ("Write to hello at brightbakery.in.", "Write to hello@brightbakery.in."),
    ("Write to hello@brightbakery dot in please.", "Write to hello@brightbakery.in please."),
    ("Look at example dot com.", "Look at example.com."),
    ("Watch the video at example.com", "Watch the video at example.com"),
    ("Download the new app at example dot com.", "Download the new app at example.com."),
    ("Download Murmur at example.com.", "Download Murmur at example.com."),
    ("I use sam at gmail dot com.", "I use sam@gmail.com."),
    ("You can reach me on sam at example dot com.", "You can reach me on sam@example.com."),
    ("Go to brightbakery dot in.", "Go to brightbakery.in."),
    ("My color dot com page is up.", "My color.com page is up."),
    ("Look at the dot in the corner.", "Look at the dot in the corner."),
    ("Meet Sam at the dot in the middle.", "Meet Sam at the dot in the middle."),
    ("Look at every dot in the form.", "Look at every dot in the form."),
    ("There is a code dot in the form.", "There is a code dot in the form."),
    ("The dot com bubble was big.", "The dot com bubble was big."),
    ("Meet Sam at 3 in the cloud.", "Meet Sam at 3 in the cloud."),
    ("Meet me at home. Dot is in.", "Meet me at home. Dot is in."),
])
func addresses(_ heard: String, _ wanted: String) {
    #expect(Cleaner.clean(heard, book: WordBook(), isEverydayWord: isEveryday) == wanted)
}

@Test func cloudIsLeftAloneWithoutClaudeInTheList() {
    #expect(WordBook().apply(to: "Ask cloud to go.", isEverydayWord: isEveryday) == "Ask cloud to go.")
}

@Test(arguments: [
    ("I use tail scale daily.", "I use Tailscale daily."),
    ("Is supabass up?", "Is Supabase up?"),
    ("The vessel is here.", "The vessel is here."),
    ("The codecs are fine.", "The codecs are fine."),
    ("codex, please.", "Codex, please."),
    ("Codex Code is new.", "Codex Code is new."),
])
func ownWords(_ heard: String, _ wanted: String) {
    let book = WordBook(words: ["Codex", "Tailscale", "Supabase", "Vercel"])
    #expect(book.apply(to: heard, isEverydayWord: isEveryday) == wanted)
}

@Test func findsAFixedWord() {
    let changes = ChangeFinder.changes(
        typed: "Please open super bass and check it.", now: "Notes. Please open Supabase and check it. More text here.")
    #expect(changes == [Change(heard: "super bass", meant: "Supabase", previous: "open", next: "and")])
}

@Test func findsAFixAtEachEnd() {
    #expect(ChangeFinder.changes(typed: "Zorven is coming today.", now: "Zorvan is coming today.").map(\.meant) == ["Zorvan"])
    #expect(ChangeFinder.changes(typed: "I am meeting Zorven.", now: "I am meeting Zorvan.").map(\.meant) == ["Zorvan"])
}

@Test(arguments: [
    ("I will go home now.", "I will go home now."),
    ("I will go home now.", "I will go home now. And then sleep."),
    ("I will go home now.", "I will drive home now."),
    ("I will go home now.", "Something else is written here."),
    ("I will go home now.", ""),
    ("I will go home now.", "i will go home now"),
])
func ignoresOrdinaryEdits(_ typed: String, _ now: String) { #expect(ChangeFinder.changes(typed: typed, now: now).isEmpty) }

@Test func learnsANameAtOnce() {
    var book = WordBook()
    #expect(book.learn(Change(heard: "Zorven", meant: "Zorvan"), isEverydayWord: isEveryday) != nil)
    #expect(book.apply(to: "Ask Zorven.", isEverydayWord: isEveryday) == "Ask Zorvan.")
}

@Test func everydayWordNeedsTwoFixes() {
    var book = WordBook()
    let change = Change(heard: "vessel", meant: "Vercel", previous: "the", next: "is")
    #expect(book.learn(change, isEverydayWord: isEveryday) == nil)
    #expect(book.apply(to: "A vessel.", isEverydayWord: isEveryday) == "A vessel.")
    #expect(book.learn(change, isEverydayWord: isEveryday) != nil)
    #expect(book.apply(to: "A vessel.", isEverydayWord: isEveryday) == "A Vercel.")
}

@Test func leavingAWordAloneResetsTheCount() {
    var book = WordBook()
    let change = Change(heard: "vessel", meant: "Vercel")
    _ = book.learn(change, isEverydayWord: isEveryday)
    book.keptAsTyped("vessel")
    #expect(book.learn(change, isEverydayWord: isEveryday) == nil)
}

@Test func cloudIsOnlyLearnedWithItsNeighbour() {
    var book = WordBook(words: ["Claude"])
    for _ in 0..<5 {
        _ = book.learn(Change(heard: "cloud", meant: "Claude", previous: "the", next: "window"), isEverydayWord: isEveryday)
    }
    #expect(book.apply(to: "The cloud window. In the cloud.", isEverydayWord: isEveryday) == "The Claude window. In the cloud.")
}

@Test func removingAFixStopsIt() {
    var book = WordBook()
    let fix = book.learn(Change(heard: "Zorven", meant: "Zorvan"), isEverydayWord: isEveryday)!
    book.remove(fix: fix)
    #expect(book.apply(to: "Zorven", isEverydayWord: isEveryday) == "Zorven")
}

private func noise(_ seconds: Double, _ level: Float) -> [Float] {
    var random = SystemRandomNumberGenerator()
    return (0..<Int(seconds * Double(Sound.rate))).map { _ in Float.random(in: -level...level, using: &random) }
}

@Test func whispersAreRaisedAndLoudSpeechIsNot() {
    let quiet = Sound.boostQuiet(noise(1, 0.002))
    #expect(Sound.loudness(quiet) > 0.05)
    #expect(quiet.allSatisfy { abs($0) <= 1 })
    let loud = noise(1, 0.5)
    #expect(Sound.boostQuiet(loud) == loud)
    let nothing = [Float](repeating: 0, count: 1000)
    #expect(Sound.boostQuiet(nothing) == nothing)
}

@Test func waitsForWhisperedLastWords() {
    let before = noise(1, 0.0005) + noise(2, 0.003)
    let isDone = { (after: [Float], least: Double) in TailWatcher(least: least).isDone(recent: (before + after).suffix(TailWatcher.looksBack), sinceStop: after.count) }
    #expect(!isDone(noise(0.5, 0.0005), 1))
    #expect(isDone(noise(0.7, 0.0005), 1))
    #expect(!isDone(noise(1.2, 0.003), 1))
    #expect(isDone(noise(0.5, 0.003) + noise(0.7, 0.0005), 1))
    #expect(isDone(noise(4.1, 0.003), 1))
    #expect(!isDone(noise(1.4, 0.0005), 1.5))
}

@Test func endsSoonAfterAFinishedSentence() {
    let spoken = noise(1, 0.0005) + noise(2, 0.003) + noise(0.5, 0.0005)
    let isDone = { (since: Double) in TailWatcher(least: 1).isDone(recent: spoken + noise(since, 0.0005), sinceStop: Int(since * Double(Sound.rate))) }
    #expect(!isDone(0.1))
    #expect(isDone(0.25))
}

@Test(arguments: [
    ("It is five point five.", "It is 5.5."),
    ("I need twenty-five of them.", "I need 25 of them."),
    ("One of them is mine.", "One of them is mine."),
    ("Two hundred and fifty pounds, please.", "£250, please."),
    ("It was ninety five percent.", "It was 95%."),
    ("Meet at 3.30 p.m. on Friday.", "Meet at 3:30 pm on Friday."),
    ("Meet at 3.30pm.", "Meet at 3:30 pm."),
    ("Meet at three: thirty p.m.", "Meet at 3:30 pm."),
    ("It is at 3.30 p.m. Update it now.", "It is at 3:30 pm. Update it now."),
    ("It is at 3 p.m. Friday.", "It is at 3 pm Friday."),
    ("It costs 250 pounds.", "It costs £250."),
    ("It costs 2,500 dollars now.", "It costs $2,500 now."),
    ("He weighs 250 pounds.", "He weighs 250 pounds."),
    ("I lost twenty pounds this year.", "I lost 20 pounds this year."),
    ("About 95 percent agree.", "About 95% agree."),
    ("Meet at five pm.", "Meet at 5 pm."),
    ("Meet at three thirty.", "Meet at 3:30."),
    ("In twenty twenty six we moved.", "In 2026 we moved."),
    ("My code is four two seven nine.", "My code is 4279."),
    ("Five, six, seven.", "5, 6, 7."),
    ("One million people.", "1 million people."),
    ("Two point five million people.", "2.5 million people."),
    ("Three thousand four hundred and twelve.", "3,412."),
    ("Fifty thousand.", "50,000."),
    ("What is the point of this?", "What is the point of this?"),
    ("Use version two point one.", "Use version 2.1."),
    ("The price is 5.50 now.", "The price is 5.50 now."),
    ("Step one is done.", "Step 1 is done."),
    ("A hundred people came.", "A hundred people came."),
    ("Zero point zero five.", "0.05."),
])
func numbers(_ said: String, _ wanted: String) {
    #expect(WordBook().apply(to: said, isEverydayWord: { _ in true }) == wanted)
}

@Test(arguments: [
    ("Inshallah, we will go.", "إن شاء الله, we will go."),
    ("In the sha'a Allah, we can start on Monday.", "إن شاء الله, we can start on Monday."),
    ("I will call you later in the Share Allah.", "I will call you later إن شاء الله."),
    ("They paddled in the shallow water.", "They paddled in the shallow water."),
    ("We sat in the shade all afternoon.", "We sat in the shade all afternoon."),
    ("Put it in the shared folder.", "Put it in the shared folder."),
    ("It was in the shell all along.", "It was in the shell all along."),
    ("I passed, alhamdulillah.", "I passed, الحمد لله."),
    ("Masha'Allah that is good.", "ما شاء الله that is good."),
    ("As-salamu alaykum everyone.", "السلام عليكم everyone."),
    ("Assalamu alaikum wa rahmatullahi wa barakatuh.", "السلام عليكم ورحمة الله وبركاته."),
    ("Jazakallah khair for the help.", "جزاك الله خيرا for the help."),
    ("La ilaha illallah.", "لا إله إلا الله."),
    ("We went to the wall and sat.", "We went to the wall and sat."),
    ("I lambdrillya, that is good.", "الحمد لله, that is good."),
    ("It is good now alhamdulillah.", "It is good now الحمد لله."),
    ("Alhamdulillah that is good.", "الحمد لله that is good."),
    ("Allah knows best.", "Allah knows best."),
])
func sayings(_ said: String, _ wanted: String) {
    let everyday: Set<String> = ["we", "went", "to", "the", "wall", "and", "sat", "knows", "best", "for", "help", "that", "is", "good"]
    #expect(WordBook().apply(to: said, isEverydayWord: { everyday.contains($0.lowercased()) }) == wanted)
}

@Test(arguments: [
    ("Mr Ghaffour is here.", "Mr Gafoor is here."),
    ("We made a bid for it.", "We made a bid for it."),
    ("Ask abid to come.", "Ask Abid to come."),
    ("My name is Abbot Gafoor.", "My name is Abid Gafoor."),
    ("The Abbot is here.", "The Abbot is here."),
    ("Mr. Gaffer is here.", "Mr. Gafoor is here."),
    ("Ask the gaffer to come.", "Ask the gaffer to come."),
])
func names(_ heard: String, _ wanted: String) {
    let known: Set<String> = ["mr", "is", "here", "the", "gaffer", "abbot", "my", "name", "we", "made", "a", "bid", "for", "it", "ask", "to", "come"]
    #expect(WordBook(words: ["Abid", "Gafoor"]).apply(to: heard, isEverydayWord: { known.contains($0.lowercased()) }) == wanted)
}

@Test func findsSpeechTheModelSkipped() {
    let speech = noise(1.5, 0.2), gap = noise(0.5, 0.001)
    let audio = gap + speech + gap + speech + gap
    #expect(Sound.missed(in: audio, from: 0.5, to: 4).isEmpty)
    #expect(Sound.missed(in: audio, from: 0.5, to: 2).map(\.upperBound) == [audio.count])
    #expect(Sound.missed(in: audio, from: 2.5, to: 4).map(\.lowerBound) == [0])
}

@Test(arguments: [
    ("Q.Z HARLOW", ["Harlow"]),
    ("mary-ann o'neil", ["Mary-Ann", "O'Neil"]),
    ("Jan van McKay", ["Jan", "Van", "McKay"]),
    ("", []),
])
func accountNamesBecomeWords(_ account: String, _ wanted: [String]) {
    #expect(WordBook.names(in: account) == wanted)
}

@Test(arguments: [
    ("Send it to Abbott by Friday.", "Send it to Abid by Friday."),
    ("My name is Abid Khafoo.", "My name is Abid Gafoor."),
    ("Ask Sean to call.", "Ask Sean to call."),
    ("Send it to Abdullah.", "Send it to Abdullah."),
    ("Send it to Abbot.", "Send it to Abid."),
    ("The Abbot is here.", "The Abbot is here."),
    ("The abbot is here.", "The abbot is here."),
])
func ownNamesWinOverLookalikes(_ heard: String, _ wanted: String) {
    var book = WordBook(words: ["Abid", "Abdul", "Gafoor", "Shona"])
    book.ownNames = ["Abid", "Abdul", "Gafoor"]
    let known: Set<String> = ["send", "it", "to", "by", "my", "name", "is", "ask", "call", "the", "abbot", "here"]
    #expect(book.apply(to: heard, isEverydayWord: { known.contains($0.lowercased()) }) == wanted)
}

@Test(arguments: [
    ("I need to see Abubaka tomorrow.", "I need to see Abubakar tomorrow."),
    ("I need to see a bubakur tomorrow.", "I need to see Abubakar tomorrow."),
    ("I need to see a baker tomorrow.", "I need to see a baker tomorrow."),
    ("Okay, I need to meet Abu Bakaya tomorrow.", "Okay, I need to meet Abubakar tomorrow."),
    ("I need to see Abu Baker's car.", "I need to see Abubakar's car."),
    ("I need to see Abu Bakr tomorrow.", "I need to see Abubakar tomorrow."),
    ("Abu Bakr as-Siddiq was the first caliph.", "Abu Bakr as-Siddiq was the first caliph."),
    ("I need to see Abu Dhabi tomorrow.", "I need to see Abu Dhabi tomorrow."),
])
func longNamesWithSoftEndings(_ heard: String, _ wanted: String) {
    let known: Set<String> = ["i", "need", "to", "see", "a", "baker", "tomorrow"]
    #expect(WordBook(words: ["Abubakar"]).apply(to: heard, isEverydayWord: { known.contains($0.lowercased()) }) == wanted)
}

@Test func noticesWordsSkippedInTheMiddle() {
    let speech = noise(3, 0.2)
    let audio = noise(0.5, 0.001) + speech + noise(0.5, 0.001)
    #expect(Sound.skipped(in: audio, words: [0.5...0.8, 2.6...3.4]) > 1.2)
    #expect(Sound.skipped(in: audio, words: [0.5...1.5, 1.6...3.4]) < 0.1)
    #expect(Sound.speechSeconds(in: audio) > 2.5)
}

@Test func keepsOneDayOfDictations() async throws {
    let folder = FileManager.default.temporaryDirectory.appending(path: "murmur-\(UUID().uuidString)")
    defer { try? FileManager.default.removeItem(at: folder) }
    let diary = Diary(folder: folder)
    let now = Date()
    let old = Diary.id(for: now.addingTimeInterval(-Diary.keepFor - 60))
    let recent = Diary.id(for: now.addingTimeInterval(-Diary.keepFor + 60))
    let sound: [Float] = [0, 0.0001, -0.25, 1]
    try await diary.save(sound, heard: "abbot", wrote: "Abbot", id: old)
    try await diary.save(sound, heard: "hello abbot", wrote: "Hello Abbot", id: recent)
    try Data("mine".utf8).write(to: folder.appending(path: "notes.json"))

    let fix = Change(heard: "Abbot", meant: "Abid")
    try await diary.add(fixes: [fix], to: recent)
    try await diary.add(fixes: [], to: recent)
    try await diary.deleteOld(now: now)
    #expect(await diary.ids() == [recent])
    #expect(await diary.entry(recent)?.fixes == [fix])
    #expect(try Diary.read(await diary.sound(recent)) == sound)
#if os(macOS)
    #expect(try folder.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup == true)
#endif

    try await diary.deleteAll()
    try await diary.add(fixes: [fix], to: recent)
    #expect(await diary.ids().isEmpty)
    #expect(FileManager.default.fileExists(atPath: folder.appending(path: "notes.json").path))
}

@Test(arguments: [
    ("Is the shared printer using a lot of paper, can we please cut it down i.e. my long reports", "Is the shared printer using a lot of paper, can we please cut it down i.e. my long reports?"),
    ("Okay, can you ask Abdul to call me.", "Okay, can you ask Abdul to call me?"),
    ("It broke. Why is it slow. Fix it.", "It broke. Why is it slow? Fix it."),
    ("Can Abdul come", "Can Abdul come?"),
    ("Do the dishes.", "Do the dishes."),
    ("Do your homework", "Do your homework"),
    ("Have a look at it.", "Have a look at it."),
    ("Should you need me, call.", "Should you need me, call."),
    ("What I need is time.", "What I need is time."),
    ("When you finish, tell me.", "When you finish, tell me."),
    ("Will is here.", "Will is here."),
    ("That is what it is.", "That is what it is."),
    ("Is it done!", "Is it done!"),
])
func questionMarks(_ heard: String, _ wanted: String) {
    #expect(Cleaner.clean(heard, book: WordBook(words: ["Abdul"]), isEverydayWord: { _ in true }) == wanted)
}

@Test(arguments: [
    ("I saw Adele.", "I saw Adele."),
    ("I saw Kamal.", "I saw Kamal."),
    ("I saw Claudia.", "I saw Claudia."),
    ("I saw Abu Bakr.", "I saw Abubakar."),
    ("I saw Hana.", "I saw Hannah."),
    ("I saw Zorvin.", "I saw Zorvan."),
])
func otherPeopleKeepTheirNames(_ text: String, _ wanted: String) {
    let book = WordBook(words: ["Adelen", "Kabal", "Claude", "Abubakar", "Hannah", "Zorvan"])
    #expect(book.apply(to: text, isEverydayWord: { ["i", "saw"].contains($0) }) == wanted)
}

@Test func anEditThatOnlySoundsAlikeIsLearned() {
    let changes = ChangeFinder.changes(typed: "It is like following right and great skills, skill that we have.", now: "It is like following writing great skills skill that we have.")
    #expect(changes.map(\.meant) == ["writing"])
    var book = WordBook()
    #expect(book.learn(changes[0], isEverydayWord: { _ in true }) == .init(heard: "right and great", meant: "writing great"))
    #expect(book.apply(to: "Turn right and stop.", isEverydayWord: { _ in true }) == "Turn right and stop.")
    #expect(ChangeFinder.changes(typed: "We should do that right away if we can.", now: "We should do that some time if we can.").isEmpty)
}

@Test(arguments: [
    ("We need to harden the server.", "We need to harden the server."),
    ("Our hardware checks should pass.", "Our hardware checks should pass."),
    ("The hardened steel is strong.", "The hardened steel is strong."),
    ("Our hardened server is up.", "Our hardened server is up."),
    ("Can you open Tovron's laptop?", "Can you open Tavrin's laptop?"),
    ("I met Tavish today.", "I met Tavish today."),
    ("I met Trevor today.", "I met Trevor today."),
    ("The problem lies with Hardinge.", "The problem lies with Hard Eng."),
    ("Is there any way that Hardinge can check?", "Is there any way that Hard Eng can check?"),
    ("Ask Hardy about it.", "Ask Hardy about it."),
    ("I spoke with Harding today.", "I spoke with Harding today."),
    ("Hardened steel is strong.", "Hardened steel is strong."),
    ("Harden the server first.", "Harden the server first."),
    ("Paint that is left out hardens quickly.", "Paint that is left out hardens quickly."),
    ("I saw James Harden today.", "I saw James Harden today."),
    ("Add an issue in Hoden regarding it.", "Add an issue in Hard Eng regarding it."),
    ("I met Hoffman in London.", "I met Hoffman in London."),
    ("The work is hard and should always be fair.", "The work is hard and should always be fair."),
    ("Hard and soft edges are fine.", "Hard and soft edges are fine."),
    ("Put it on the Oak Desk then.", "Put it on the Oak Desk then."),
    ("The rusty desk is old.", "The rusty desk is old."),
])
func listedNamesAreFoundWhereANameFits(_ text: String, _ wanted: String) {
    let everyday: Set = ["harden", "hardened", "hardware", "hardy", "harding", "trevor", "hardens", "ross", "desk", "oak", "rusty"]
    let book = WordBook(words: ["Hard Eng", "Tavrin", "RustDesk"])
    #expect(book.apply(to: text, isEverydayWord: { everyday.contains($0) }) == wanted)
}

@Test(arguments: [
    ("Check bookings at greedmotion dot com.", "Check bookings@greenmotion.com."),
    ("Check bookings at goodmotion dot com.", "Check bookings@greenmotion.com."),
    ("Have a look at greedmotion.com today.", "Have a look at greenmotion.com today."),
    ("Check bookings at greenmotion dot com.", "Check bookings@greenmotion.com."),
    ("Check bookings at slowmotion dot com.", "Check bookings@slowmotion.com."),
    ("Check bookings at greenmotions dot com.", "Check bookings@greenmotions.com."),
    ("It was a good motion to pass.", "It was a good motion to pass."),
    ("Greed is not good.", "Greed is not good."),
])
func aListedNameIsUsedInsideAnAddress(_ text: String, _ wanted: String) {
    let book = WordBook(words: ["Green Motion"])
    #expect(Cleaner.clean(text, book: book, isEverydayWord: { !$0.contains("motion") || $0 == "motion" }) == wanted)
}

/// Mistakes that were fixed. Each stays here for good.
@Test(arguments: [
    ("Okay, I need to meet Abu Bakaya tomorrow.", "Okay, I need to meet Abubakar tomorrow."),
    ("I have to visit Abu Bakr on Sunday at five P.m", "I have to visit Abubakar on Sunday at 5 pm"),
    ("Did you open Merma today?", "Did you open Murmur today?"),
    ("She wrote better E-bars and we've been testing them", "She wrote better evals and we've been testing them"),
    ("E-bars are slow.", "Evals are slow."),
    ("It is making noise in my kitchen.why is that? Can you stop it please?", "It is making noise in my kitchen. Why is that? Can you stop it please?"),
    ("Open main.swift and example.com/what now", "Open main.swift and example.com/what now"),
    ("Is it done?the build is slow.", "Is it done? The build is slow."),
    ("Why is it going on so long?", "Why is it going on so long?"),
    ("That is why it is going on.", "That is why it is going on."),
    ("My name is Abbot Gafoor.", "My name is Abid Gafoor."),
])
func realMistakes(_ heard: String, _ wanted: String) throws {
    let saved = #"{"words":["Murmur","evals","Abubakar","Abid","Gafoor"],"evidence":{},"fixes":[{"heard":"merma","meant":"Murmur"},{"heard":"e-bars","meant":"evals"}]}"#
    var book = try JSONDecoder().decode(WordBook.self, from: Data(saved.utf8))
    book.ownNames = ["Abid", "Gafoor"]
    let unknown: Set<String> = ["merma", "bakaya", "bakr", "abu", "gafoor", "abid"]
    #expect(Cleaner.clean(heard, book: book, isEverydayWord: { !unknown.contains($0.lowercased()) }) == wanted)
}

@Test(arguments: [
    ("My mom is here.", "My mum is here."), ("I'll call Mom's doctor.", "I'll call Mum's doctor."),
    ("The color of the theater is gray.", "The colour of the theatre is grey."), ("Organize the canceled orders.", "Organise the cancelled orders."),
    ("Colors look nice.", "Colours look nice."), ("We analyzed the organization.", "We analysed the organisation."),
    ("What size is the prize?", "What size is the prize?"), ("Resize it and seize the day.", "Resize it and seize the day."),
    ("It was a humorous and glamorous show.", "It was a humorous and glamorous show."),
    ("The World Trade Center and Taylor Gray.", "The World Trade Center and Taylor Gray."),
    ("Install the license for the program.", "Install the license for the program."), ("Set color-scheme in main.color now.", "Set color-scheme in main.color now."),
    ("Emphasize it.", "Emphasise it."), ("The horizon is wide.", "The horizon is wide."),
])
func writesBritishEnglish(_ heard: String, _ wanted: String) {
    #expect(Cleaner.clean(heard, book: WordBook(words: []), isEverydayWord: { _ in true }) == wanted)
}

@Test(arguments: [
    ("I also feel like sometimes it doesn't rain. maybe that's the right season.", "I also feel like sometimes it doesn't rain. Maybe that's the right season."),
    ("It doesn't open the shop, it just shows a lot of adverts.", "It doesn't open the shop. It just shows a lot of adverts."),
    ("I also feel like sometimes it doesn't open the shop, it just shows a lot of adverts. maybe that's the right page, I'm just a bit lost.", "I also feel like sometimes it doesn't open the shop. It just shows a lot of adverts. Maybe that's the right page. I'm just a bit lost."),
    ("Did you record it, can I check?", "Did you record it, can I check?"),
    ("We didn't decide on the paint colours, we just started painting.", "We didn't decide on the paint colours. We just started painting."),
    ("Can we actually sell the old chairs, we don't need that anymore.", "Can we actually sell the old chairs? We don't need that anymore."),
    ("If it doesn't work, it just stops.", "If it doesn't work, it just stops."),
    ("I don't know what they do, it just stops.", "I don't know what they do, it just stops."),
    ("Clear out the cupboard i.e. my shelf", "Clear out the cupboard i.e. my shelf"),
    ("I use macOS. iPhone is fine.", "I use macOS. iPhone is fine."),
    ("See Dr. smith now.", "See Dr. smith now."),
    ("What if I am in Iceland?", "What if I am in Iceland?"),
    ("Ameen.", "آمين."),
    ("I have five. Six are broken.", "I have 5. 6 are broken."),
    ("From the top of the hill: can we p walk together?", "From the top of the hill: can we walk together?"),
    ("Packing things more neatly s so we can leave earlier", "Packing things more neatly so we can leave earlier"),
    ("Let's go with plan b today.", "Let's go with plan b today."),
    ("Okay, I need to, uh, meet him tomorrow.", "Okay, I need to meet him tomorrow."),
    ("Um, I think we should, uh, start again.", "I think we should start again."),
    ("I was, ah, waiting for the, the build.", "I was waiting for the build."),
    ("Ah, that makes sense.", "That makes sense."),
    ("Maybe, maybe that's the right road.", "Maybe that's the right road."),
    ("I want to I want to open the page.", "I want to open the page."),
    ("We need, we need more time.", "We need more time."),
    ("Services call the core, the core knows nothing.", "Services call the core, the core knows nothing."),
    ("Emma Stone is starring in La La Land.", "Emma Stone is starring in La La Land."),
    ("We can not go by street by street.", "We can not go by street by street."),
    ("It goes on and on and on.", "It goes on and on and on."),
    ("It called Hannah, Hannah.", "It called Hannah, Hannah."),
    ("No, no, that is very, very good.", "No, no, that is very, very good."),
    ("It is done. So we should clean up.", "It is done. So we should clean up."),
    ("إن شاء ٱلله.", "إن شاء الله."), ("جزاك الله خير.", "جزاك الله خيرا."), ("Ma شاء الله. That looks good.", "ما شاء الله. That looks good."),
    ("استغفر الله", "أستغفر الله"),
    ("Set the x axis and press q twice.", "Set the x axis and press q twice."),
    ("Is y bigger than the letter p here?", "Is y bigger than the letter p here?"),
    ("Use a different claud account.", "Use a different Claude account."),
])
func wholeSentences(_ heard: String, _ wanted: String) {
    #expect(Cleaner.clean(heard, book: WordBook(words: ["Claude"]), isEverydayWord: { !["ameen", "claud"].contains($0.lowercased()) }) == wanted)
}

@Test func learningSticksWhenTheSameWordStaysElsewhere() throws {
    var book = WordBook(words: [])
    let first = ChangeFinder.changes(typed: "I like to bake bread and I love konafa.", now: "I like to bake bread and I love kunafa.")
    #expect(first.count == 1)
    first.forEach { _ = book.learn($0, isEverydayWord: { !$0.lowercased().hasSuffix("nafa") }) }
    #expect(ChangeFinder.changes(typed: "I changed this from Kunafa to Kunafa.", now: "I changed this from Konafa to Kunafa.").isEmpty)
    #expect(Cleaner.clean("I love konafa.", book: book, isEverydayWord: { !$0.lowercased().hasSuffix("nafa") }) == "I love kunafa.")
}

private func ends(_ typed: String, _ looks: [String?]) -> [Change] {
    var edit = EditWatch(typed: typed)
    for look in looks { if case .finish = edit.saw(look) { break } }
    return ChangeFinder.changes(typed: typed, now: edit.ending)
}

@Test(arguments: [nil, "", "Write a message…", "Reply to Claude, or type / for commands"])
func learnsAnEditThatIsSentStraightAway(_ afterSending: String?) {
    let typed = "For widlers it would be different, wouldn't it?", fixed = "For windows it would be different, wouldn't it?"
    let looks = [typed, typed, "For wi it would be different, wouldn't it?", fixed, fixed] + [String?](repeating: afterSending, count: 6)
    #expect(ends(typed, looks) == [Change(heard: "widlers", meant: "windows", previous: "For", next: "it")])
}

@Test(arguments: [0.2, 0.3, 0.5])
func learnsAnEditSentRightAfterTheLastKey(_ wait: Double) {
    let start = "Please remove all the ", end = " from this page."
    for offset in stride(from: 0.0, to: 0.25, by: 0.01) {
        var edit = EditWatch(typed: start + "slot" + end), time = offset
        while time < 9 {
            let now = time < 2 ? start + "slot" + end : time < 2.3 ? start + "slo" + end : time < 2.3 + wait ? start + "slop" + end : ""
            if case .finish = edit.saw(now, after: edit.untilNextLook) { break }
            time += edit.untilNextLook
        }
        #expect(ChangeFinder.changes(typed: start + "slot" + end, now: edit.ending).map(\.meant) == ["slop"])
    }
}

@Test(arguments: [0.01, 0.03, 0.05, 0.08, 0.12])
func neverLearnsAHalfTypedWord(_ wait: Double) {
    let typed = "Please ask Murrowan about it.", name = "Murrowen"
    for offset in stride(from: 0.0, to: 0.25, by: 0.01) {
        var edit = EditWatch(typed: typed), time = offset
        while time < 9 {
            let typing = time - 2, keys = min(Int(max(typing, 0) / 0.12) + 1, name.count)
            let sent = typing >= 0.12 * Double(name.count - 1) + wait
            let now = typing < 0 ? typed : sent ? "" : typed.replacingOccurrences(of: "Murrowan", with: String(name.prefix(keys)))
            if case .finish = edit.saw(now, after: edit.untilNextLook) { break }
            time += edit.untilNextLook
        }
        #expect([[], [name]].contains(ChangeFinder.changes(typed: typed, now: edit.ending).map(\.meant)))
    }
}

@Test func deletingSlowlyBeforeOtherTextTeachesNothing() {
    let typed = "I think this is different.", other = " See you soon."
    let looks = stride(from: typed.count, through: 0, by: -1).flatMap { count in [String](repeating: String(typed.prefix(count)) + other, count: 2) }
    var edit = EditWatch(typed: typed)
    for look in looks { if case .finish = edit.saw(look, after: 0.05) { break } }
    #expect(ChangeFinder.changes(typed: typed, now: edit.ending).isEmpty)
}

@Test func listsAnUnusualWordTypedOverADifferentOne() throws {
    func type(_ word: String, into book: inout WordBook) -> WordBook.Fix? {
        let typed = "Can we not check why?", now = "Can we not check \(word)?"
        #expect(ChangeFinder.changes(typed: typed, now: now).isEmpty)
        return ChangeFinder.unlike(typed: typed, now: now).first.flatMap { book.list($0, typed: typed, isEverydayWord: { ["london", "table"].contains($0.lowercased()) }) }
    }
    var book = WordBook()
    #expect(type("London", into: &book) == nil && type("table", into: &book) == nil && type("Vaem365", into: &book) == nil)
    #expect(type("tabel", into: &book) == nil && book.words.isEmpty)
    let fix = try #require(type("Vaem", into: &book))
    #expect(book.words == ["Vaem"] && book.fixes.isEmpty)
    book.undo(fix)
    #expect(book.words.isEmpty && type("Vaem", into: &book) == nil)
    #expect(type("tabel", into: &book) != nil)
}

@Test func deletingTheWholeTextTeachesNothing() {
    let typed = "I think this is different."
    let looks = stride(from: typed.count, through: 0, by: -1).map { String(typed.prefix($0)) } + [String](repeating: "", count: 6)
    #expect(ends(typed, looks).isEmpty)
}

@Test func anEditIsFoundAmongOlderText() {
    #expect(ChangeFinder.holds("Ask Zorven about it today.", in: "Hello there. Ask Zorvan about it today. Thanks."))
    #expect(!ChangeFinder.holds("Ask Zorven about it today.", in: "Write a message…"))
}

@Test func readsBackEverySample() throws {
    let file = FileManager.default.temporaryDirectory.appending(path: "murmur-\(UUID()).wav")
    defer { try? FileManager.default.removeItem(at: file) }
    for count in [1, 37_706, 160_001] {
        let samples = (0..<count).map { Float($0 % 100) / 100 }
        try Diary.write(samples, to: file)
        #expect(try Diary.read(file) == samples)
    }
}

@Test(arguments: [
    ("Look online, look at latest research, ETC.", "Look online, look at latest research, etc."),
    ("Bring pens, paper, ETC", "Bring pens, paper, etc."),
    ("Pens, paper, ETC, and then we can go.", "Pens, paper, etc., and then we can go."),
    ("Pens, paper, etc. and some glue.", "Pens, paper, etc. and some glue."),
    ("Pens, paper, et cetera.", "Pens, paper, etc."),
    ("Did you buy pens, paper, ETC?", "Did you buy pens, paper, etc.?"),
    ("Open /etc/hosts and /etc now.", "Open /etc/hosts and /etc now."),
])
func writesEtc(heard: String, wanted: String) {
    let once = Cleaner.clean(heard, book: WordBook(words: ["Claude"]), isEverydayWord: { _ in true })
    #expect(once == wanted)
    #expect(Cleaner.clean(once, book: WordBook(words: ["Claude"]), isEverydayWord: { _ in true }) == wanted)
}

@Test(arguments: [
    ("Sri Ramakrishna. Was he a teacher?", "Sri Ramakrishna. Was he a teacher?"),
    ("Sri Lanka, then home.", "Sri Lanka, then home."),
    ("السلام عليكم.", "السلام عليكم."),
    ("I read about Sri Ramakopa.", "I read about Sri Ramakopa."),
])
func writesTheGreeting(heard: String, wanted: String) {
    let odd: Set<String> = ["sri", "ramakopa", "saramar", "kupa", "ramakrishna", "lanka"]
    #expect(Cleaner.clean(heard, book: WordBook(words: ["Claude"]), isEverydayWord: { !odd.contains($0.lowercased()) }) == wanted)
}

@Test(arguments: [
    ("Did you commit the changes to cloud.md with the rest?", "Did you commit the changes to CLAUDE.md with the rest?"),
    ("Add that rule to the Claude's.md so you stop asking.", "Add that rule to the CLAUDE.md so you stop asking."),
    ("Read Claude dot md again.", "Read CLAUDE.md again."),
    ("Check agents.md first.", "Check AGENTS.md first."),
    ("Can you ask Claude Codes to stop?", "Can you ask Claude Code to stop?"),
    ("A clean point cloud makes it easier.", "A clean point cloud makes it easier."),
    ("I moved it over to Cloudflare last week.", "I moved it over to Cloudflare last week."),
])
func keepsFilesAndBrands(heard: String, wanted: String) {
    #expect(Cleaner.clean(heard, book: WordBook(words: ["Claude", "Codex"]), isEverydayWord: { $0.lowercased() != "cloudflare" }) == wanted)
}

@Test func keepsRabbitMQ() {
    let got = Cleaner.clean("Is RabbitMQ still running?", book: WordBook(words: ["Abid"]), isEverydayWord: { $0 != "rabbitmq" })
    #expect(got == "Is RabbitMQ still running?")
}

private let ordinary = Set("""
    a adrenaline and arm on ask can carmen clara corey daily fractured give had has he hillary i is meet need needs of oxygen patient piper pressure prima queen \
    ready report river said she started stop summarise takes tests the this to today tomorrow was with planters impairment median nerve sensation cessation along mild attention pointing tremor fast past there vowel sounds present every word rude effect reduced power smoking clinic left door
    """.split(whereSeparator: \.isWhitespace).map(String.init))

@Test(arguments: [
    ("She takes adoxaban daily.", "She takes edoxaban daily."),
    ("Stop the metaprolol today.", "Stop the metoprolol today."),
    ("He has pylonephritis.", "He has pyelonephritis."),
    ("Beta methazone daily.", "Betamethasone daily."),
    ("He takes prima queen daily.", "He takes prima queen daily."),
    ("Started pentoprazole, today.", "Started pantoprazole, today."),
    ("The patient has diarrhea.", "The patient has diarrhoea."),
    ("The patient has hypokalemia.", "The patient has hypokalaemia."),
    ("Hemoglobin is ready.", "Haemoglobin is ready."),
    ("Give on dancetron today.", "Give ondansetron today."),
    ("He takes levo carnitine daily.", "He takes levocarnitine daily."),
    ("He takes Glycomit daily.", "He takes Glycomet daily."),
    ("There was attention tremor and fast pointing.", "There was intention tremor and past pointing."),
    ("There was mild impairment of cessation along the median nerve.", "There was mild impairment of sensation along the median nerve."),
    ("The planters were downgoing.", "The plantars were downgoing."),
])
func writesMedicalWords(heard: String, wanted: String) {
    #expect(Cleaner.clean(heard, book: WordBook(words: []), isEverydayWord: { ordinary.contains($0.lowercased()) }) == wanted)
}

@Test(arguments: [
    "Smoking cessation was reduced in the left clinic.", "The planters are on the left of the door.", "The effect was reduced power.", "Fast pointing is rude.", "Vowel sounds are present in every word.",
    "I need to meet Lar tomorrow.", "She had hyperkalaemia.", "She had hypokalaemia.", "The patient is hypoglycaemic today.", "He has a hemithorax.", "He takes chloroxine daily.",
    "He takes clinidine daily.", "She takes hydroxyzine daily.", "She takes hydralazine daily.", "Clara said the report is ready.", "I need to meet Hillary tomorrow.",
])
func leavesRealMedicalWordsAndNames(text: String) {
    #expect(Cleaner.clean(text, book: WordBook(words: []), isEverydayWord: { ordinary.contains($0.lowercased()) }) == text)
}

@Test func leavesYourOwnWordsAlone() {
    let clean = { Cleaner.clean("I need Pentoprazol today.", book: WordBook(words: $0), isEverydayWord: { ordinary.contains($0.lowercased()) }) }
    #expect(clean(["Pentoprazol"]) == "I need Pentoprazol today.")
    #expect(clean([]) == "I need pantoprazole today.")
}

@Test func medicalWordsAreBritish() {
    for word in MedicalWords.general + MedicalWords.drugs { #expect(British.spell(word, leaving: []) == word) }
}

@Test func neverLearnsAChangedNumber() {
    var book = WordBook(words: [])
    #expect(book.learn(Change(heard: "20", meant: "10", previous: "around", next: "and"), isEverydayWord: { _ in true }) == nil)
    #expect(book.learn(Change(heard: "10", meant: "20", previous: "around"), isEverydayWord: { _ in false }) == nil)
    book = try! JSONDecoder().decode(WordBook.self, from: Data(#"{"words":[],"fixes":[{"heard":"around 10","meant":"around 20"}],"evidence":{}}"#.utf8))
    #expect(book.apply(to: "It is around 10%.", isEverydayWord: { _ in true }) == "It is around 10%.")
}

@Test(arguments: [
    ("The gap is 5 mm.", "The gap is 5 mm."),
    ("It is 10 MM wide.", "It is 10 MM wide."),
    ("Measure it in mm please.", "Measure it in mm please."),
    ("It is 10 m wide and 20 g heavy.", "It is 10 m wide and 20 g heavy."),
    ("Mm, yes.", "Yes."),
    ("Zero point zero zero five.", "0.005."),
    ("The code is four four two seven.", "The code is 4427."),
    ("Call oh seven seven double four one two.", "Call 0774412."),
    ("Oh one of them went.", "Oh one of them went."),
    ("I want a double one.", "I want a double one."),
    ("I met Yasmeen today.", "I met Yasmeen today."),
    ("Amen.", "Amen."),
    ("The end of this section is done.", "The end of this section is done."),
    ("Ask Sarah Koston about it.", "Ask Sarah Koston about it."),
    ("Sarah Koston called.", "Sarah Koston called."),
    ("Please ask Zorvina Koston.", "Please ask Zorvina Koston."),
    ("When you change it, it works.", "When you change it, it works."),
    ("The ERR trap ran.", "The ERR trap ran."),
    ("Why is going on holiday so expensive?", "Why is going on holiday so expensive?"),
    ("Cloud is dark today.", "Cloud is dark today."),
])
func leavesPlainWordsAndNumbersAlone(_ heard: String, _ wanted: String) {
    let everyday: (String) -> Bool = { !["yasmeen", "Yasmeen", "koston", "Koston", "zorvina", "Zorvina"].contains($0) }
    #expect(Cleaner.clean(heard, book: WordBook(words: ["Claude"]), isEverydayWord: everyday) == wanted)
}

@Test func leavesAMedicineAloneWhenTwoSoundTheSame() {
    let medical = Medical(words: [], drugs: ["Cefocef", "Zefocef"], lookAlikes: [])
    #expect(medical.fix("Give sefosef now.", isEverydayWord: { $0 != "sefosef" }) == "Give sefosef now.")
    let spellings = Medical(words: [], drugs: ["Aciclovir", "Acyclovir"], lookAlikes: [])
    #expect(spellings.fix("Give asiklovir now.", isEverydayWord: { $0 != "asiklovir" }) == "Give Aciclovir now.")
}

@Test func leavesNoCommaBehindAFiller() {
    #expect(Fillers.clean("And, um, I'm not sure.") == "And I'm not sure.")
    #expect(Fillers.clean("It's hard, and, you know, sometimes they can't.") == "It's hard, and sometimes they can't.")
    #expect(Fillers.clean("If you know, tell me.") == "If you know, tell me.")
    #expect(Fillers.clean("And you know, it works.") == "And you know, it works.")
}

@Test func cutsLongRecordingsAtAPause() {
    let rate = Sound.rate
    var audio = (0..<(rate * 70)).map { Float(sin(Double($0) * 0.1)) * 0.2 }
    for i in (rate * 25)..<(rate * 26) { audio[i] = 0 }
    let pieces = Sound.pieces(audio)
    #expect(pieces.first!.lowerBound == 0 && pieces.last!.upperBound == audio.count)
    #expect(zip(pieces, pieces.dropFirst()).allSatisfy { $0.upperBound == $1.lowerBound })
    #expect(pieces.allSatisfy { $0.count <= rate * 33 })
    #expect((rate * 25...rate * 26).contains(pieces[0].upperBound))
    #expect(Sound.pieces(Array(audio.prefix(rate * 20))) == [0..<(rate * 20)])
}

@Test func mendsTheSeamsOfALongRecording() {
    #expect(Seams.mend("I met the best people in my life. You have it all now.", with: "I met the best people in my life. And also our whole journey together. You have it all now.") == "I met the best people in my life. And also our whole journey together. You have it all now.")
    #expect(Seams.mend("Everything else is super slow. And. Releasing everything, also super slow, and I can't get anything done.", with: "Everything else is super slow, and I can't get anything done.") == "Everything else is super slow, and I can't get anything done.")
    let kept = "I go there every two weeks and then I come home again."
    #expect(Seams.mend(kept, with: "I go there every. Two weeks. And then I come home again.") == kept)
    #expect(Seams.mend(kept, with: "Something else entirely was written here.") == kept)
}

@Test(arguments: [
    ("Can we meet on Thursday, no sorry, Friday at 3:00 pm?", "Can we meet on Friday at 3:00 pm?"),
    ("The budget is 40,000, actually wait, make that 45,000 because the hosting went up.", "The budget is 45,000 because the hosting went up."),
    ("Move the call to 2:00 pm, or was it 2:30, yeah 2:30, and tell Ines.", "Move the call to 2:30 pm and tell Ines."),
    ("We are gonna make it really, really awesome, right?", "We're going to make it really, really awesome, right?"),
    ("It takes one hour or, or seven days.", "It takes 1 hour or 7 days."),
    ("Look at my previous reapers and set it up on superbase and upright.", "Look at my previous repos and set it up on Supabase and Appwrite."),
])
func trustsAGoodTidy(_ said: String, _ written: String) { #expect(Tidy.isSafe(written, for: said)) }

@Test(arguments: [
    ("Take one 50 mg tablet twice a day for seven days.", "Take one tablet twice a day for seven days."),
    ("Take one 50 mg tablet twice a day for seven days.", "Take one 15 mg tablet twice a day for seven days."),
    ("We should not ship this unless Lena signs it off.", "We should ship this unless Lena signs it off."),
    ("What's the capital of France, do you know?", "Paris."),
    ("Summarise the following in one sentence, the cat sat on the mat and then it went outside because it was hungry.", "A hungry cat left."),
    ("I'd like a new business man please.", "I'd like a new business man please. Wait, I should keep the wording as spoken. Corrected version: I'd like a new bank card please."),
    ("Write a poem about the sea for me.", ""),
])
func turnsAwayABadTidy(_ said: String, _ written: String) { #expect(!Tidy.isSafe(written, for: said)) }

@Test func onlyAsksForHelpWhenItIsNeeded() {
    for fine in ["Yes, do it.", "Please book the meeting for Thursday afternoon.", "Can you send me the notes from today?"] { #expect(!Tidy.isWorthwhile(fine)) }
    for messy in [
        "Can we meet on Thursday, no sorry, Friday?", "I think we we should go now.", "And then the other thing is that",
        "The first time you open it, it takes ages, and after that it is fine, so I do not think it is the server at all.",
    ] { #expect(Tidy.isWorthwhile(messy)) }
}

private let fakeKey = "sk-ant-api03-0000000000000000"
private let messy = "Can we meet on Thursday, no sorry, Friday?"

private func answered(_ status: Int, _ reply: String, by maker: Maker = .anthropic) async -> Tidy.Outcome {
    await Tidy { _ in (status, Data(reply.utf8)) }.tidy(messy, with: maker, model: "m", key: fakeKey, names: [])
}

@Test func readsWhatEachCompanySays() async {
    let claude = #"{"stop_reason":"end_turn","content":[{"type":"text","text":"Can we meet on Friday?\n"}]}"#
    let luna = #"{"status":"completed","output":[{"type":"reasoning"},{"type":"message","content":[{"type":"output_text","text":"Can we meet on Friday?"}]}]}"#
    #expect(await answered(200, claude) == .tidied("Can we meet on Friday?"))
    #expect(await answered(200, luna, by: .openAI) == .tidied("Can we meet on Friday?"))
    #expect(await answered(200, claude.replacingOccurrences(of: "end_turn", with: "max_tokens")) == .kept)
    #expect(await answered(200, "not json") == .kept)
    #expect(await answered(500, "{}") == .kept)
    #expect(await answered(401, "{}").wasRefused)
    let lost = Tidy { _ in throw CancellationError() }
    #expect(await lost.tidy(messy, with: .openAI, model: "m", key: fakeKey, names: []) == .kept)
    #expect(await lost.newest(for: .anthropic, key: fakeKey) == .problem("Could not reach Anthropic. Check your internet, then try again."))
    #expect(await answered(404, "{}") == .gone)
}

@Test func sendsTheNewestListedWords() throws {
    let many = ["Murrowen", "Brontell"] + (1...150).map { "word\($0)x" }
    let body = try #require(Tidy.body("Ask her about it.", for: .openAI, model: "m", names: many))
    let text = String(decoding: body, as: UTF8.self)
    #expect(text.contains("Murrowen, Brontell, word1x") && text.contains("word98x") && !text.contains("word99x"))
    let none = try #require(Tidy.body("Ask her about it.", for: .openAI, model: "m", names: []))
    #expect(!String(decoding: none, as: UTF8.self).contains("Words they often use"))
}

private let gem = #"{"candidates":[{"content":{"parts":[{"text":"secret","thought":true},{"text":"Can we meet on Friday?\n"}]},"finishReason":"STOP"}]}"#

private func said(_ reply: String) -> String { gem.replacingOccurrences(of: "Can we meet on Friday?\\n", with: reply) }

/// "Ask Murrowan about the plan." with one doubtful word, six seconds in.
private func doubtful(_ piece: String = "\u{2581}Murrowan", choices: [String] = ["\u{2581}Murrowan", "\u{2581}Morrow"], text: String = "Ask Murrowan about the plan.") -> Heard {
    let steps = ["\u{2581}Ask", piece, "\u{2581}about", "\u{2581}the", "\u{2581}pl", "an", "."].enumerated().map { i, one in
        Step(piece: one, sure: i == 1 ? 0.4 : 0.99, choices: i == 1 ? choices : [], opens: i == 0)
    }
    return Heard(text: text, main: text, times: [5...5.5, 6...7, 7...7.5, 8...8.5, 9...9.5], length: 20, steps: steps)
}

private func heard(_ status: Int, _ reply: String, seconds: Int = 20, _ words: Heard = doubtful()) async -> Tidy.Outcome {
    let tidy = Tidy { ask in
        let body = String(decoding: ask.body ?? Data(), as: UTF8.self)
        #expect(ask.path == "/v1beta/models/m:generateContent" && body.contains("Murrowen") && body.contains("[Murrowan") && body.count < 250_000)
        return (status, Data(reply.utf8))
    }
    return await tidy.hear([Float](repeating: 0.1, count: seconds * Sound.rate), heard: words, with: .google, model: "m", key: "k", names: ["Murrowen"], pack: { _ in nil })
}

@Test func listensToTheDoubtfulPart() async {
    #expect(await heard(200, said("Murrowan => Murrowen")) == .tidied("Ask Murrowen about the plan."))
    #expect(await heard(200, said("OK")) == .kept)
    #expect(await heard(200, said("Murrowan => Murrowen").replacingOccurrences(of: "STOP", with: "SAFETY")) == .kept)
    #expect(await heard(400, #"{"error":{"details":[{"reason":"API_KEY_INVALID"}]}}"#) == .refused("Google did not accept that key. Check that you copied all of it."))
    #expect(await heard(503, "{}") == .kept)
    #expect(await heard(404, "{}") == .gone)
    #expect(await heard(200, said("Murrowan => Murrowen"), seconds: 601) == .kept)
    #expect(await heard(200, said("Murrowan => Murrowen"), Heard(text: "Ask Murrowan.")) == .kept)
}

@Test func findsWhereItWasNotSure() {
    #expect(doubtful().marked == "Ask [Murrowan/Morrow] about the plan.")
    #expect(doubtful().doubts?.map(\.word) == [1])
    #expect(doubtful().clips(of: [Float](repeating: 0.1, count: 20 * Sound.rate)).count == 5 * Sound.rate)
    let comma = doubtful(choices: ["\u{2581}Murrowan", ","])
    #expect(comma.doubts?.map(\.isAboutAWord) == [false] && comma.marked == "Ask Murrowan about the plan.")
    #expect(doubtful(text: "So yes. Ask Murrowan about the plan.").doubts?.map(\.word) == [3])
    #expect(Heard(text: "Anything.", doubts: nil).clips(of: [1, 2, 3]) == [1, 2, 3])
    let lines = "1\t0.99\t\u{2581}Ask\n0\t0.4\t\u{2581}Murrowan\t\u{2581}Murrowan\t\u{2581}Morrow\n"
    #expect(Step.read(lines) == [Step(piece: "\u{2581}Ask", sure: 0.99, choices: [], opens: true), Step(piece: "\u{2581}Murrowan", sure: 0.4, choices: ["\u{2581}Murrowan", "\u{2581}Morrow"], opens: false)])
}

@Test func putsCorrectionsInWhole() {
    let one = Heard(text: "Put the Zorven in the Zorvenry, then \"the Zorven.\"")
    #expect(one.corrected(by: "Zorven => Zorvan") == "Put the Zorvan in the Zorvenry, then \"the Zorvan.\"")
    #expect(one.corrected(by: "OK") == one.text && one.corrected(by: "dog => bat\nnonsense") == one.text)
    #expect(one.corrected(by: "[Zorvenry,] => $1 \\ costs,") == "Put the Zorven in the $1 \\ costs, then \"the Zorven.\"")
}

@Test func putsAnEverydayWordRightOnlyWhereItWasInDoubt() {
    let text = "Put it over there and there car is fine.", pieces = ["Put", "it", "over", "there", "and", "there", "car", "is", "fine", "."]
    let steps = pieces.enumerated().map { i, one in
        Step(piece: one == "." ? one : "\u{2581}" + one, sure: i == 5 ? 0.4 : 0.99, choices: i == 5 ? ["\u{2581}there", "\u{2581}their"] : [], opens: i == 0)
    }
    let there = Heard(text: text, main: text, times: (0..<9).map { Double($0)...Double($0) + 0.5 }, length: 10, steps: steps)
    #expect(there.doubts?.map(\.word) == [5])
    let everyday: Set<String> = ["put", "it", "over", "there", "and", "car", "is", "fine", "their"]
    #expect(there.corrected(by: "there => their", everyday: everyday) == "Put it over there and their car is fine.")
}

@Test func doesNotOverdoACorrection() {
    #expect(doubtful().corrected(by: "Ask Murrowan about => Ask") == "Ask Murrowan about the plan.")
    #expect(Heard(text: "Leave the red one by the door.").corrected(by: "the => their") == "Leave the red one by the door.")
    let the = doubtful("\u{2581}the", choices: ["\u{2581}the", "\u{2581}their"], text: "Ask the about the plan.")
    #expect(the.corrected(by: "the => their") == "Ask their about the plan.")
}

@Test func asksNoMoreAboutLearnedWords() {
    #expect(doubtful().unsettled(by: WordBook(words: ["Murrowen"])).doubts?.count == 1)
    #expect(doubtful().unsettled(by: WordBook(words: ["Murrowan"])).doubts?.isEmpty == true)
}

@Test func listsAWordPutRightTwice() throws {
    var book = WordBook()
    let everyday: (String) -> Bool = { !$0.lowercased().hasPrefix("murrow") }
    func hearAgain() { book.learnWords(from: "Please ask Murrowan about the plan.", putRight: "Please ask Murrowen about the plan.", isEverydayWord: everyday) }
    hearAgain()
    #expect(book.words.isEmpty)
    book = try JSONDecoder().decode(WordBook.self, from: JSONEncoder().encode(book))
    hearAgain()
    #expect(book.words == ["Murrowen"])
    book.remove(word: "Murrowen")
    (0..<5).forEach { _ in hearAgain() }
    #expect(book.words.isEmpty)
    func hearText() { book.learnWords(from: "Please read the test today.", putRight: "Please read the text today.", isEverydayWord: everyday) }
    hearText()
    hearText()
    book.learnWords(from: "That text is fine.", putRight: "That text is fine.", isEverydayWord: everyday)
    hearText()
    hearText()
    #expect(book.words.isEmpty)
    hearText()
    #expect(book.words == ["text"])
}

@Test func shortensLongPausesOnly() throws {
    func tone(_ seconds: Double, _ level: Float) -> [Float] { (0..<Int(seconds * Double(Sound.rate))).map { level * sin(Float($0) * 0.3) } }
    let quiet = tone(3, 0.0005)
    let long = Sound.withoutPauses(tone(1, 0.2) + quiet + tone(1, 0.2))
    #expect(abs(Double(long.count) / Double(Sound.rate) - 2.4) < 0.1)
    let short = tone(1, 0.2) + tone(0.6, 0.0005) + tone(1, 0.2)
    #expect(Sound.withoutPauses(short) == short)
    let whisper = tone(1, 0.002) + tone(1, 0.001) + tone(1, 0.002)
    #expect(Sound.withoutPauses(whisper) == whisper)
    #expect(Sound.withoutPauses([]).isEmpty)
    let back = try Wav.unpack(Wav.packSmall(short))
    #expect(back.count == short.count && zip(back, short).allSatisfy { abs($0 - $1) < 0.0001 })
}

@Test func countsWhatEachAnswerCost() async throws {
    let spent = Mutex<[Maker: Double]>([:])
    let used: [Maker: String] = [
        .google: #""usageMetadata":{"promptTokenCount":1000,"candidatesTokenCount":100,"thoughtsTokenCount":100}"#,
        .openAI: #""usage":{"input_tokens":1000,"output_tokens":200}"#, .anthropic: #""usage":{"input_tokens":1000,"output_tokens":200}"#,
    ]
    for (status, maker) in [(200, Maker.google), (200, .openAI), (200, .anthropic), (500, .google)] {
        let tidy = Tidy(send: { _ in (status, Data("{\(used[maker]!)}".utf8)) }) { maker, cost in spent.withLock { $0[maker, default: 0] += cost } }
        _ = await tidy.tidy(messy, with: maker, model: "m", key: fakeKey, names: [])
    }
    let all = spent.withLock { $0 }
    #expect(abs(all[.google]! - 0.003) < 1e-9 && abs(all[.openAI]! - 0.0002) < 1e-9 && abs(all[.anthropic]! - 0.0002) < 1e-9)
}

@Test func theMenuShowsEachModelAndItsCost() throws {
    var choice = TidyChoice()
    #expect(choice.menu.isEmpty)
    choice.add(.google, key: "AQ.0000", model: "m")
    #expect(choice.menu == [.init(maker: .google, title: "Tidy with AI", cost: "$0.00", isUsed: true)])
    choice.spend(0.004, on: .google)
    #expect(choice.menu[0].cost == "<$0.01")
    choice.spend(1.346, on: .google)
    choice.pick(.google)
    #expect(choice.menu[0].cost == "$1.35" && choice.active == nil)
    choice.add(.anthropic, key: fakeKey, model: "m")
    #expect(choice.menu.map(\.title) == ["Claude Haiku", "Gemini Helium"] && choice.active == nil)
    choice.pick(.anthropic)
    #expect(choice.menu.map(\.isUsed) == [true, false])
    choice.pick(.google)
    #expect(choice.active == .google)
    choice.remove(.google)
    choice.add(.google, key: "AQ.0000", model: "m")
    #expect(choice.menu[1].cost == "$1.35")
    let old = #"{"isOn":true,"maker":"google","endings":{"google":"0000"},"models":{"google":"m"},"lookedAt":{}}"#
    #expect(try JSONDecoder().decode(TidyChoice.self, from: Data(old.utf8)).menu[0].cost == "$0.00")
}

@Test func theKeyPicksTheMaker() {
    #expect(Maker(key: "AIza" + "Sy000000000000000000000000000000000") == .google)
    #expect(Maker(key: "AQ.Ab0000000000000000-_") == .google)
    #expect(Maker(key: "sk-proj-00000000.00000000") == nil)
    #expect(Maker(key: fakeKey) == .anthropic)
    #expect(Maker(key: "sk-proj-0000000000000000") == .openAI)
    for wrong in ["", "hello", "sk-ant-admin01-0000000000000000", "sk-admin-0000000000000000", fakeKey + "\r\nx: y", fakeKey + " "] { #expect(Maker(key: wrong) == nil) }

    var choice = TidyChoice()
    #expect(choice.active == nil)
    choice.add(.openAI, key: "sk-proj-000000000000abcd", model: "m")
    choice.add(.anthropic, key: fakeKey, model: "m")
    #expect(choice.active == .openAI && choice.endings[.openAI] == "abcd")
    choice.choose(.anthropic)
    choice.remove(.anthropic)
    #expect(choice.active == .openAI)
    choice.isOn = false
    #expect(choice.active == nil)
    choice.remove(.openAI)
    #expect(choice.maker == nil)
}

@Test func remembersTheTidyingChoiceButNotTheKey() throws {
    var choice = TidyChoice()
    choice.add(.anthropic, key: "sk-ant-api03-secretsecret1234", model: "m")
    let saved = try JSONEncoder().encode(choice)
    #expect(try JSONDecoder().decode(TidyChoice.self, from: saved) == choice)
    #expect(!String(decoding: saved, as: UTF8.self).contains("secret"))
}

private let haikus = #"{"data":[{"id":"claude-haiku-5","created_at":"2026-01-01T00:00:00Z"},{"id":"claude-haiku-7","created_at":"2028-01-01T00:00:00Z"},{"id":"claude-opus-9","created_at":"2029-01-01T00:00:00Z"},{"id":"claude-haiku-6-5","created_at":"2027-01-01T00:00:00Z"}]}"#

/// Lists the models above, and gives each one's status when it is tried.
private func shop(_ statuses: [String: Int]) -> Tidy {
    Tidy { ask in
        guard let body = ask.body else { return (200, Data(haikus.utf8)) }
        let sent = String(decoding: body, as: UTF8.self)
        let status = statuses.first { sent.contains("\"\($0.key)\"") }?.value ?? 500
        return (status, Data(#"{"stop_reason":"end_turn","content":[{"type":"text","text":"Can we meet on Friday?"}]}"#.utf8))
    }
}

@Test func usesTheNewestModelThatWorks() async {
    let lunas = #"{"data":[{"id":"gpt-6-luna","created":1789406102},{"id":"gpt-6-luna-healthcare","created":1795119471},{"id":"gpt-5.6-luna","created":1782228658}]}"#
    #expect(Maker.openAI.models(in: Data(lunas.utf8)) == ["gpt-6-luna", "gpt-5.6-luna"])
    let gems = #"{"models":[{"name":"models/gemini-helium"},{"name":"models/gemini-4-helium"},{"name":"models/gemini-5-helium-live"},{"name":"models/gemini-10-helium"},{"name":"models/gemini-9-neon"}]}"#
    #expect(Maker.google.models(in: Data(gems.utf8)) == ["gemini-10-helium", "gemini-4-helium", "gemini-helium"])
    #expect(await shop(["claude-haiku-7": 200]).newest(for: .anthropic, key: fakeKey, using: "claude-haiku-6-5") == .model("claude-haiku-7"))
    #expect(await shop(["claude-haiku-7": 400]).newest(for: .anthropic, key: fakeKey, using: "claude-haiku-6-5") == .model("claude-haiku-6-5"))
    #expect(await shop([:]).newest(for: .anthropic, key: fakeKey, using: "claude-haiku-7") == .model("claude-haiku-7"))
    #expect(await shop(["claude-haiku-7": 429]).newest(for: .anthropic, key: fakeKey) == .problem(Maker.anthropic.problem(status: 429)))
}

@Test func looksForANewerModelOnceADay() {
    var choice = TidyChoice()
    let start = Date(timeIntervalSince1970: 1_000_000)
    choice.add(.anthropic, key: fakeKey, model: "old", now: start)
    #expect(!choice.shouldLook(for: .anthropic, now: start + 3600) && choice.shouldLook(for: .anthropic, now: start + 90_000))
    choice.use("new", for: .anthropic)
    choice.use("new", for: .openAI)
    #expect(choice.models == [.anthropic: "new"])
}

@Test(arguments: [
    ("Can we meet on Thursday, no, Friday at ten?", "Can we meet on Friday at ten?"),
    ("Let's do coffee at two, actually three.", "Let's do coffee at three."),
    ("Book the red room, I mean the blue room, for the meeting.", "Book the blue room, for the meeting."),
    ("Push it to the staging branch. Scratch that. Push it to main.", "Push it to main."),
    ("Call me at 8. Sorry, 9 tomorrow.", "Call me at 9 tomorrow."),
    ("It's not the money that keeps pe-, that keeps people in.", "It's not the money that keeps people in."),
    ("Look at different parts of the, of the truth.", "Look at different parts of the truth."),
    ("Can I, can I use my card abroad?", "Can I use my card abroad?"),
    ("I was walking down Brick Lane, sorry, Chocolate Lane, but it rained.", "I was walking down Chocolate Lane, but it rained."),
    ("We flew to New York, no, San Francisco last week.", "We flew to San Francisco last week."),
    ("Put it on the kitchen table, no, dining table please.", "Put it on the dining table please."),
    ("I met John in Paris, sorry, London last year.", "I met John in London last year."),
])
func dropsWhatWasTakenBack(_ said: String, _ meant: String) {
    #expect(Corrections.clean(said) == meant)
}

@Test(arguments: [
    "I actually enjoyed the film a lot.", "No, I don't think that's right.", "There is no reason to wait.",
    "Report the head, the review line and the hook work.", "We had had enough of it.", "It was a very, very old house.",
    "We sell clear glass, brown glass, green glass.", "Never share it with the trainer, the client, or anyone.",
    "When you change it, it works.", "Watch the video, the video has no sound.", "I'd rather have tea than coffee.",
    "Sorry, I missed your call.", "Do you know what I mean when I say it's slow?", "We need thirty, thirty chairs.",
])
func keepsWhatWasMeant(_ said: String) {
    #expect(Corrections.clean(said) == said)
}

@Test func turnsDownOnlyWhatTheMicrophoneCanHear() {
    let code = OtherSounds.code
    #expect(OtherSounds.macReaches(transport: code("bltn"), source: code("ispk")) && OtherSounds.macReaches(transport: code("bltn"), source: nil))
    #expect(OtherSounds.macReaches(transport: code("hdmi"), source: nil) && OtherSounds.macReaches(transport: code("airp"), source: nil))
    #expect(!OtherSounds.macReaches(transport: code("bltn"), source: code("hdpn")) && !OtherSounds.macReaches(transport: code("blue"), source: nil))
    #expect(!OtherSounds.macReaches(transport: code("usb "), source: nil) && !OtherSounds.macReaches(transport: code("grup"), source: nil))
    #expect(OtherSounds.windowsReaches(formFactor: 1) && OtherSounds.windowsReaches(formFactor: 9))
    #expect(!OtherSounds.windowsReaches(formFactor: 3) && !OtherSounds.windowsReaches(formFactor: 5) && !OtherSounds.windowsReaches(formFactor: -1))
}
