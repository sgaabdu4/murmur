public enum Cleaner {
    public static func clean(_ text: String, book: WordBook, soundsLike: [WordBook.Fix] = [], isEverydayWord: (String) -> Bool) -> String {
        let written = book.apply(to: British.spell(Fillers.clean(Addresses.write(Gaps.fill(Etc.spell(Sayings.sameLetters(text))), isEverydayWord: isEverydayWord)), leaving: book.words), soundsLike: soundsLike, isEverydayWord: isEverydayWord)
        let lines = Line.split(Medical.standard.fix(Examination.fix(written), leaving: book.words, isEverydayWord: isEverydayWord))
        return Line.join(lines.map { Line(tokens: Questions.mark(Sentences.tidy($0.tokens))) })
    }
}
