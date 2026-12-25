public enum Cleaner {
    public static func clean(_ text: String, book: WordBook, soundsLike: [WordBook.Fix] = [], isEverydayWord: (String) -> Bool) -> String {
        let lines = Line.split(book.apply(to: British.spell(Fillers.clean(Gaps.fill(Etc.spell(Sayings.sameLetters(text)))), leaving: book.words), soundsLike: soundsLike, isEverydayWord: isEverydayWord))
        return Line.join(lines.map { Line(tokens: Questions.mark(Sentences.tidy($0.tokens))) })
    }
}
