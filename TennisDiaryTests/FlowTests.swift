import Foundation
import Testing
@testable import TennisDiary

struct ReviewTests {
    private let calendar = CalendarViewModel()

    @Test func onlyFinishedTrainingsWithoutAReviewWait() {
        let waiting = calendar.entries.filter(calendar.needsReview).map(\.id)
        #expect(waiting == ["wed"])
    }

    @Test func reviewNeedsTextAndDropsEmptyAdvice() throws {
        let entry = try #require(calendar.entry("wed"))
        let training = try #require(entry.training)
        let model = ReviewViewModel(training: training, end: entry.end, nextTraining: calendar.nextTraining(with: training.player, after: entry.end))
        #expect(model.due == SampleData.date(10, 16))
        #expect(!model.canSave)
        _ = model.addAdvice()
        #expect(!model.canSave)
        model.advice[0].text = " Гледай топката "
        _ = model.addAdvice()
        #expect(model.canSave && model.hasChanges)

        calendar.save(model.review, for: "wed")
        let saved = try #require(calendar.entry("wed"))
        #expect(saved.training?.review?.advice.map(\.text) == ["Гледай топката"])
        #expect(!calendar.needsReview(saved))
    }

    @Test func dueDateFallsBackToAWeekLater() throws {
        let entry = try #require(calendar.entry("sat"))
        let model = ReviewViewModel(training: try #require(entry.training), end: entry.end, nextTraining: nil)
        #expect(model.due == entry.end.addingTimeInterval(7 * 24 * 60 * 60))
    }

    @Test func editingATrainingKeepsItsReview() throws {
        let entry = try #require(calendar.entry("mon"))
        let model = EditTrainingViewModel(coachSports: [.tennis, .padel], player: SampleData.maria, entry: entry)
        model.goal = "Нова цел"
        #expect(model.entry.id == "mon")
        #expect(model.entry.training?.goal == "Нова цел")
        #expect(model.entry.training?.review == entry.training?.review)
    }
}

struct BlockTests {
    @Test func movingTheStartKeepsTheLength() {
        let model = EditBlockViewModel(day: SampleData.date(10))
        model.end = model.start.addingTimeInterval(2 * 60 * 60)
        model.start = SampleData.date(11, 9)
        #expect(model.end == SampleData.date(11, 11))
    }

    @Test func endMustBeAfterStart() {
        let model = EditBlockViewModel(day: SampleData.date(10))
        model.end = model.start
        #expect(!model.isValid)
    }

    @Test func allDayBlockCoversEveryDayAndReopensTheSame() {
        let model = EditBlockViewModel(day: SampleData.date(20))
        model.isAllDay = true
        model.end = SampleData.date(22)
        let calendar = CalendarViewModel()
        calendar.save(model.entry)
        for day in 20...22 { #expect(calendar.entries(on: SampleData.date(day)).map(\.id) == [model.entry.id]) }
        #expect(calendar.entries(on: SampleData.date(23)).isEmpty)

        let reopened = EditBlockViewModel(entry: model.entry)
        #expect(reopened.isAllDay)
        #expect(reopened.entry == model.entry)
    }

    @Test func savingTwiceDoesNotDuplicate() throws {
        let calendar = CalendarViewModel()
        let count = calendar.entries.count
        calendar.save(try #require(calendar.entry("court")))
        #expect(calendar.entries.count == count)
    }
}

struct ResetPasswordTests {
    @Test func wrongCodeShowsAnErrorUntilItChanges() {
        let model = ResetPasswordViewModel(email: "maria@example.com")
        model.sendCode()
        #expect(model.secondsToResend == 30)
        model.code = SampleData.wrongResetCode
        #expect(!model.checkCode())
        #expect(model.isCodeWrong)
        model.code = "12345"
        #expect(!model.isCodeWrong)
        #expect(!model.checkCode())
        model.code = "123456"
        #expect(model.checkCode())
    }
}

struct NotificationTests {
    @Test func readingMovesThemDown() throws {
        let model = NotificationsViewModel()
        #expect(model.unread.count == 2)
        model.markRead(try #require(model.unread.first))
        #expect(model.unread.count == 1)
        model.markAllRead()
        #expect(model.unread.isEmpty)
        #expect(model.read.count == 5)
    }
}

struct PhotoTests {
    @Test func brokenPhotoIsRejected() async {
        #expect(await PhotoResizer.thumbnail(from: Data("not a photo".utf8)) == nil)
    }
}

struct DiaryTests {
    @Test func statsMatchWhatTheCoachSees() {
        let model = DiaryViewModel()
        #expect(model.stats.count == 12)
        model.filter = .solo
        #expect(model.stats.count == 4)
        #expect(model.stats.minutes == 60 + 45 + 60 + 30)
        #expect(model.stats.averageRating == 3.25)
    }

    @Test func monthsAreNewestFirst() {
        let model = DiaryViewModel()
        #expect(model.months.map(\.month.monthYear) == ["Декември 2026", "Ноември 2026", "Октомври 2026"])
        #expect(model.months.first?.entries.first?.id == "solo-dec-9")
        model.sportFilter = .padel
        model.filter = .coached
        #expect(model.months.flatMap(\.entries).allSatisfy { $0.sport == .padel })
    }

    @Test func savingEditsOrAddsASession() throws {
        let model = DiaryViewModel()
        var session = try #require(model.solo.first)
        session.focus = "Друго"
        model.save(session)
        #expect(model.solo.count == 4)
        model.save(SoloSession(sport: .tennis, start: SampleData.now, focus: "Нова"))
        #expect(model.solo.count == 5)
        model.delete(session.id)
        #expect(!model.solo.contains { $0.id == session.id })
    }

    @Test func aSessionNeedsTextAndKeepsARemovedSport() {
        let model = LogSessionViewModel(sports: [.tennis], session: SoloSession(sport: .padel, start: SampleData.now, focus: " "))
        #expect(!model.canSave)
        #expect(model.sports == [.tennis, .padel])
        model.session.focus = "Воле"
        #expect(model.canSave && model.hasChanges)
    }
}

struct TranslationTests {
    private struct Catalog: Decodable {
        struct Entry: Decodable {
            let localizations: [String: Localization]?
            let shouldTranslate: Bool?
        }
        struct Localization: Decodable {}
        let strings: [String: Entry]
    }

    /// Reads the catalogs in the project, so a text that Xcode added without English fails here.
    @Test(arguments: ["Localizable", "SampleData"]) func everyTextHasEnglish(table: String) throws {
        let project = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let data = try Data(contentsOf: project.appending(path: "TennisDiary/Resources/\(table).xcstrings"))
        let strings = try JSONDecoder().decode(Catalog.self, from: data).strings
        #expect(strings.count > 80)
        #expect(strings.filter { !$0.key.isEmpty && $0.value.shouldTranslate != false && $0.value.localizations?["en"] == nil }.keys.sorted() == [])
    }

    @Test func countsUseTheRightForm() {
        #expect(String(localized: "\(1) съвета") == "1 съвет")
        #expect(String(localized: "\(3) съвета") == "3 съвета")
        #expect(SportsViewModel(sports: [.padel], upcoming: [.padel: 1]).removalMessage(for: .padel).hasPrefix("Имаш 1 предстояща тренировка"))
    }
}
