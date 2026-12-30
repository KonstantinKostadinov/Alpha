import Testing
@testable import TennisDiary

struct SportTagTests {
    @Test func tagIsHiddenOnlyForTheViewersSingleSport() {
        #expect(!Sport.tennis.needsTag(for: [.tennis]))
        #expect(Sport.padel.needsTag(for: [.tennis]))
        #expect(Sport.tennis.needsTag(for: [.tennis, .padel]))
    }
}

struct EditTrainingTests {
    private let both: [Sport] = [.tennis, .padel]

    @Test func oneCommonSportHidesTheField() {
        let model = EditTrainingViewModel(coachSports: both, player: SampleData.ivan)
        #expect(model.sportChoice == .hidden)
        #expect(model.sport == .tennis)
        #expect(model.canChooseOtherSport)
    }

    @Test func twoCommonSportsStartWithTheLastOneUsed() {
        var player = SampleData.maria
        player.lastSport = .padel
        let model = EditTrainingViewModel(coachSports: both, player: player)
        #expect(model.sportChoice == .segmented(both))
        #expect(model.sport == .padel)
        #expect(!model.canChooseOtherSport)
    }

    @Test func otherSportOffersEverythingAndWarns() {
        let model = EditTrainingViewModel(coachSports: both, player: SampleData.ivan)
        model.chooseOtherSport()
        #expect(model.sportChoice == .menu(both))
        #expect(model.sport == .padel)
        #expect(model.isSportMissingFromPlayer)
    }

    @Test func noCommonSportOffersTheCoachsSportsAndWarns() {
        let model = EditTrainingViewModel(coachSports: [.tennis], player: SampleData.nia)
        #expect(model.sportChoice == .menu([.tennis]))
        #expect(model.isSportMissingFromPlayer)
    }

    @Test func changingThePlayerRecalculatesTheSport() {
        let model = EditTrainingViewModel(coachSports: both, player: SampleData.ivan)
        model.chooseOtherSport()
        model.player = SampleData.nia
        #expect(model.sportChoice == .hidden)
        #expect(model.sport == .padel)
        #expect(!model.isSportMissingFromPlayer)
    }
}

struct SportsTests {
    @Test func lastSportStays() {
        let model = SportsViewModel(sports: [.tennis])
        model.toggle(.tennis)
        #expect(model.sports == [.tennis])
        #expect(model.showsLastSportError)
    }

    @Test func playerRemovesASportWithoutAQuestion() {
        let model = SportsViewModel(sports: [.tennis, .padel])
        model.toggle(.padel)
        #expect(model.sports == [.tennis])
        #expect(model.pendingRemoval == nil)
    }

    @Test func coachConfirmsWhenTrainingsAreAhead() {
        let upcoming = CalendarViewModel().upcomingTrainings
        #expect(upcoming[.padel] == 3)
        let model = SportsViewModel(sports: [.tennis, .padel], upcoming: upcoming)
        model.toggle(.padel)
        #expect(model.pendingRemoval == .padel)
        #expect(model.sports == [.tennis, .padel])
        model.confirmRemoval(of: .padel)
        #expect(model.sports == [.tennis])
    }
}

struct AccountTests {
    @Test func registrationNamesTheNextMissingThing() {
        let model = EmailAuthViewModel(mode: .register, role: .player)
        model.name = " "
        #expect(model.hint == "Въведи име и фамилия.")
        model.name = "Мария Петрова"
        model.email = "maria@example"
        #expect(model.hint == "Въведи имейл.")
        model.email = "maria@example.com"
        model.newPassword = "1234567"
        #expect(model.hint == "Паролата трябва да е поне 8 символа.")
        model.newPassword = "12345678"
        model.confirmation = "12345679"
        #expect(model.hint == "Паролите не съвпадат.")
        model.confirmation = "12345678"
        #expect(model.hint == "Избери поне един спорт.")
        model.toggle(.tennis)
        #expect(model.hint == nil)
    }

    @Test func coachRegistersWithACityAndAPhone() {
        let model = EmailAuthViewModel(mode: .register, role: .coach)
        model.name = "Георги Иванов"
        model.email = "georgi@example.com"
        model.newPassword = "12345678"
        model.confirmation = "12345678"
        model.toggle(.tennis)
        model.city = " "
        #expect(model.hint == "Въведи град.")
        model.city = "Пловдив"
        #expect(model.hint == "Въведи телефон.")
        model.phone = "+359 00 000 0001"
        #expect(model.hint == nil)
    }

    @Test func newAccountShowsWhatWasTyped() throws {
        let app = AppCoordinator()
        let model = EmailAuthViewModel(mode: .register, role: .coach)
        (model.name, model.email, model.city, model.phone) = ("Петър Илиев ", "petar@example.com", "Варна ", "0000000")
        app.signIn(as: .coach, sports: [.padel], new: model.newAccount)
        guard case .coach(let coordinator) = app.flow else { Issue.record("not a coach"); return }
        let coach = coordinator.profile.coach
        #expect([coach.name, coach.email, coach.city, coach.phone] == ["Петър Илиев", "petar@example.com", "Варна", "0000000"])
        #expect(coach.sports == [.padel])
    }

    @Test func appleAndGoogleKeepTheirNameAndEmail() throws {
        let app = AppCoordinator()
        app.signIn(as: .player, new: NewAccount(city: "", phone: ""))
        guard case .player(let coordinator) = app.flow else { Issue.record("not a player"); return }
        let player = coordinator.profile.player
        #expect([player.name, player.email] == [SampleData.maria.name, SampleData.maria.email])
        #expect(player.city.isEmpty)
    }

    @Test func phoneIsOptionalOnlyForPlayers() {
        #expect(PhoneRules.isValid(" ", for: .player))
        #expect(!PhoneRules.isValid(" ", for: .coach))
        for role in [Role.player, .coach] {
            #expect(PhoneRules.isValid(" +359 (0)00 000-0001 ", for: role))
            for phone in ["123456", "0000000000000000", "0888 abc 123", "+", "12+345678"] { #expect(!PhoneRules.isValid(phone, for: role)) }
        }
    }

    @Test func deletingNeedsTheRightPassword() async {
        let model = DeleteAccountViewModel(role: .player, email: "maria@example.com", delay: .zero)
        model.confirm()
        model.password = "wrong"
        await model.delete()
        #expect(model.isPasswordWrong)
        #expect(model.step == .password)
        model.password = SampleData.password
        await model.delete()
        #expect(model.step == .done)
    }
}

struct ListTests {
    @Test func coachSearchCombinesCitySportAndText() {
        let model = FindCoachesViewModel(sports: [.padel], city: "софия")
        #expect(model.results.map(\.id) == ["nikolay", "martin"])
        model.query = "изток"
        #expect(model.results.map(\.id) == ["martin"])
        model.query = ""
        model.toggle(.sport(.padel))
        #expect(model.results.count == 4)
    }

    @Test func playersCityFiltersOnlyWhenGiven() {
        #expect(FindCoachesViewModel(sports: Sport.allCases, city: "Варна").results.isEmpty)
        let model = FindCoachesViewModel(sports: Sport.allCases, city: "")
        #expect(model.results.count == 4)
        #expect(model.available == [.sport(.tennis), .sport(.padel)])
    }

    @Test func coachWithoutAClubShowsTheCity() {
        var coach = SampleData.georgi
        #expect(coach.place == "ТК Академик · София")
        #expect(coach.clubOrCity == "ТК Академик")
        coach.club = ""
        #expect(coach.place == "София")
        #expect(coach.clubOrCity == "София")
    }

    @Test func calendarFiltersHideBlocks() {
        let model = CalendarViewModel()
        #expect(model.entries(on: model.selectedDay).count == 5)
        model.sportFilter = .padel
        #expect(model.entries(on: model.selectedDay).map(\.id) == ["nia"])
    }

    @Test func datesReadAsInTheDesign() {
        let date = SampleData.date(7, 18)
        #expect(date.shortDay == "пн, 7 дек")
        #expect(date.longDay == "Понеделник, 7 декември")
        #expect(date.time == "18:00")
        #expect(SampleData.date(10).relativeDay(to: SampleData.now) == "утре")
    }
}
