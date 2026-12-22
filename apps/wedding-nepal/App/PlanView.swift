import SwiftUI

struct PlanView: View {
    @EnvironmentObject var store: WeddingStore
    @State private var mode = 0

    private var l: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, l) }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                Picker("", selection: $mode) {
                    Text("📋 " + t("timeline")).tag(0)
                    Text("👥 " + t("guestList")).tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16).padding(.vertical, 8)
                if mode == 0 { TimelineList() } else { GuestListView() }
            }
            .background(Theme.bg)
            .navigationTitle(t("tabPlan"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { LanguageToggle() } }
        }
        .navigationViewStyle(.stack)
    }
}

struct TimelineList: View {
    @EnvironmentObject var store: WeddingStore
    @State private var addStage: String? = nil
    @State private var newTitle = ""

    private var l: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, l) }

    var body: some View {
        let rows = store.taskRows()
        let done = rows.filter { $0.task.done }.count
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(t("checklistProgress")).fontWeight(.semibold)
                        Spacer()
                        Text(Fmt.num(done, l) + "/" + Fmt.num(rows.count, l) + "  (" + Fmt.percent(rows.isEmpty ? 0 : Double(done) * 100 / Double(rows.count), l) + ")").fontWeight(.bold)
                    }
                    ProgressLine(fraction: rows.isEmpty ? 0 : Double(done) / Double(rows.count), color: Theme.crimson)
                }
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 18).fill(Theme.crimson.opacity(0.10)))

                ForEach(store.rituals.stages) { st in
                    let stageRows = rows.filter { $0.task.stage == st.id }
                    HStack {
                        Text(st.name(l)).font(.headline)
                        Spacer()
                        Text(Fmt.num(stageRows.filter { $0.task.done }.count, l) + "/" + Fmt.num(stageRows.count, l)).font(.caption).foregroundColor(.secondary)
                        Button { addStage = st.id } label: { Image(systemName: "plus.circle.fill").foregroundColor(Theme.crimson) }
                            .accessibilityLabel(t("addTask"))
                    }
                    .padding(.top, 10)
                    ForEach(stageRows) { r in taskRow(r) }
                }
            }
            .padding(16)
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
        }
        .alert(t("addTask"), isPresented: Binding(get: { addStage != nil }, set: { if !$0 { addStage = nil } })) {
            TextField(t("taskTitle"), text: $newTitle)
            Button(t("save")) {
                if let s = addStage, !newTitle.trimmingCharacters(in: .whitespaces).isEmpty {
                    store.addCustomTask(stage: s, title: newTitle.trimmingCharacters(in: .whitespaces))
                }
                newTitle = ""; addStage = nil
            }
            Button(t("cancel"), role: .cancel) { newTitle = ""; addStage = nil }
        }
    }

    private func taskRow(_ r: TaskRow) -> some View {
        HStack(alignment: .center, spacing: 10) {
            Button { store.setTaskDone(r.task, !r.task.done) } label: {
                Image(systemName: r.task.done ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(r.task.done ? Theme.emerald : Theme.crimson)
            }
            .buttonStyle(.plain)
            VStack(alignment: .leading, spacing: 2) {
                Text(r.title).font(.subheadline)
                    .strikethrough(r.task.done)
                    .foregroundColor(r.task.done ? .secondary : .primary)
                if let db = r.daysBefore {
                    let when = db >= 0 ? Fmt.num(db, l) + " " + t("daysBefore") : Fmt.num(-db, l) + " " + t("afterWedding")
                    let wd = store.profile.weddingEpochDay
                    Text(wd >= 0 ? when + " · " + Fmt.formatDay(wd - db) : when).font(.caption2).foregroundColor(.secondary)
                }
            }
            Spacer()
            if r.task.custom {
                Button(role: .destructive) { store.deleteTask(r.task) } label: { Image(systemName: "trash") }.buttonStyle(.borderless)
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 12).fill(Theme.card))
    }
}

struct GuestEditor: View {
    @EnvironmentObject var store: WeddingStore
    @Environment(\.dismiss) private var dismiss
    let existing: Guest?

    @State private var name = ""
    @State private var side = GuestSide.bride
    @State private var count = 1
    @State private var invited = false
    @State private var rsvp = Rsvp.pending
    @State private var note = ""
    @State private var loaded = false

    private var l: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, l) }

    var body: some View {
        NavigationView {
            Form {
                TextField(t("guestName"), text: $name)
                Picker(t("side"), selection: $side) {
                    Text(t("brideSide")).tag(GuestSide.bride)
                    Text(t("groomSide")).tag(GuestSide.groom)
                }
                .pickerStyle(.segmented)
                Stepper(t("headcount") + ": " + Fmt.num(count, l), value: $count, in: 1...500)
                Toggle(t("invited"), isOn: $invited)
                Picker(t("rsvp"), selection: $rsvp) {
                    Text(t("pending")).tag(Rsvp.pending)
                    Text(t("yes")).tag(Rsvp.yes)
                    Text(t("no")).tag(Rsvp.no)
                }
                TextField(t("includes"), text: $note)
                if let e = existing {
                    Button(role: .destructive) { store.deleteGuest(e); dismiss() } label: { Text(t("delete")) }
                }
            }
            .navigationTitle(existing == nil ? t("addGuest") : t("edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(t("cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(t("save")) {
                        var g = existing ?? Guest(name: name)
                        g.name = name.trimmingCharacters(in: .whitespaces)
                        g.side = side; g.headcount = count; g.invited = invited; g.rsvp = rsvp
                        g.note = note.trimmingCharacters(in: .whitespaces)
                        store.saveGuest(g)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                guard !loaded else { return }
                loaded = true
                if let e = existing {
                    name = e.name; side = e.side; count = max(1, e.headcount); invited = e.invited; rsvp = e.rsvp; note = e.note
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}

struct GuestListView: View {
    @EnvironmentObject var store: WeddingStore
    @State private var filter = "all"
    @State private var showAdd = false
    @State private var editing: Guest? = nil

    private var l: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, l) }

    private func guestSummary(_ gs: GuestStats) -> String {
        let invited: String = t("invited") + ": " + Fmt.num(gs.invited, l) + "/" + Fmt.num(gs.families, l)
        let confirmed: String = t("confirmed") + ": " + Fmt.num(gs.confirmedPeople, l)
        let pending: String = t("pending") + ": " + Fmt.num(gs.pending, l)
        return invited + "   ·   " + confirmed + "   ·   " + pending
    }

    var body: some View {
        let gs = store.guestStats
        let list = store.data.guests.filter { filter == "all" || $0.side == filter }
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    StatCard(label: t("guests"), value: Fmt.num(gs.people, l), color: Theme.crimson, sub: Fmt.num(gs.families, l) + " " + t("families"))
                    StatCard(label: t("brideSide"), value: Fmt.num(gs.brideSide, l), color: Theme.rose)
                    StatCard(label: t("groomSide"), value: Fmt.num(gs.groomSide, l), color: Theme.indigo)
                }
                Text(guestSummary(gs))
                    .font(.caption).foregroundColor(.secondary)
                HStack {
                    ChipPicker(options: [("all", t("all")), (GuestSide.bride, t("brideSide")), (GuestSide.groom, t("groomSide"))], selection: $filter)
                    Button { showAdd = true } label: { Image(systemName: "plus.circle.fill").font(.title2).foregroundColor(Theme.crimson) }
                        .accessibilityLabel(t("addGuest"))
                }
                if list.isEmpty {
                    Button { showAdd = true } label: { Label(t("addGuest"), systemImage: "plus") }
                        .buttonStyle(.borderedProminent).frame(maxWidth: .infinity).padding(24)
                }
                ForEach(list) { g in guestCard(g) }
            }
            .padding(16)
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
        }
        .sheet(isPresented: $showAdd) { GuestEditor(existing: nil) }
        .sheet(item: $editing) { g in GuestEditor(existing: g) }
    }

    private func guestCard(_ g: Guest) -> some View {
        let bride = g.side == GuestSide.bride
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                ZStack {
                    Circle().fill((bride ? Theme.rose : Theme.indigo).opacity(0.15))
                    Text(String(g.name.prefix(1))).fontWeight(.bold).foregroundColor(bride ? Theme.rose : Theme.indigo)
                }
                .frame(width: 40, height: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Text(g.name).fontWeight(.semibold)
                    Text((bride ? t("brideSide") : t("groomSide")) + " · " + Fmt.num(g.headcount, l) + " " + t("headcount")).font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                Chip(text: g.rsvp == Rsvp.yes ? t("yes") : (g.rsvp == Rsvp.no ? t("no") : t("pending")),
                     color: g.rsvp == Rsvp.yes ? Theme.emerald : (g.rsvp == Rsvp.no ? Theme.red : Theme.marigoldDeep))
                Button { editing = g } label: { Image(systemName: "pencil") }.buttonStyle(.borderless)
            }
            HStack {
                Button {
                    var x = g; x.invited.toggle(); store.saveGuest(x)
                } label: {
                    Label(t("invited"), systemImage: g.invited ? "checkmark.square.fill" : "square").font(.caption)
                        .foregroundColor(g.invited ? Theme.emerald : .secondary)
                }
                .buttonStyle(.plain)
                Spacer()
                Button {
                    var x = g
                    x.rsvp = g.rsvp == Rsvp.pending ? Rsvp.yes : (g.rsvp == Rsvp.yes ? Rsvp.no : Rsvp.pending)
                    store.saveGuest(x)
                } label: { Text(t("rsvp") + " ↻").font(.caption) }
                .buttonStyle(.borderless)
            }
        }
        .cardStyle()
    }
}
