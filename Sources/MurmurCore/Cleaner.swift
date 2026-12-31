public enum Cleaner {
    public static func clean(_ text: String, book: WordBook, isEverydayWord: (String) -> Bool) -> String {
        let written = book.apply(to: British.spell(Corrections.clean(Fillers.clean(Addresses.write(Gaps.fill(Etc.spell(Sayings.sameLetters(text))), isEverydayWord: isEverydayWord))), leaving: book.words), isEverydayWord: isEverydayWord)
        let lines = Line.split(Medical.standard.fix(Examination.fix(written), leaving: book.words, isEverydayWord: isEverydayWord))
        return Line.join(lines.map { Line(tokens: Questions.mark(Sentences.tidy($0.tokens))) })
    }
}
