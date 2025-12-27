import SwiftUI
import UniformTypeIdentifiers

struct CSVDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.commaSeparatedText] }
    var text: String

    init(text: String) {
        self.text = text
    }

    init(configuration: ReadConfiguration) throws {
        if let data = configuration.file.regularFileContents,
           let str = String(data: data, encoding: .utf8) {
            text = str
        } else {
            text = ""
        }
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let data = text.data(using: .utf8)!
        return .init(regularFileWithContents: data)
    }
}

struct SettingsView: View {
    @ObservedObject var settings: UserSettings
    @ObservedObject var store: ActivityStore

    @State private var weightError: String?
    @FocusState private var weightFocused: Bool

    @State private var showExporter = false
    @State private var exportDocument: CSVDocument?
    @State private var showImporter = false

    var body: some View {
        NavigationView {
            Form {
                
                // MARK: - Kolory wykresów
                Section(header: Text("Kolory wykresów")) {
                    ColorPicker("Kroki", selection: $settings.stepsColor)
                    ColorPicker("Dystans", selection: $settings.distanceColor)
                    ColorPicker("Kalorie", selection: $settings.caloriesColor)
                    ColorPicker("Aktualna godzina", selection: $settings.currentTimeLineColor)
                }

                // MARK: - Cel dzienny
                Section(header: Text("Cel dzienny")) {
                    Stepper(
                        value: $settings.dailyStepGoal,
                        in: 1000...50000,
                        step: 500
                    ) {
                        Text("Cel kroków: \(settings.dailyStepGoal)")
                    }
                }

                // MARK: - Masa ciała
                Section(header: Text("Masa ciała")) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Waga (kg)")
                            Spacer()
                            TextField(
                                "70",
                                value: $settings.weightKg,
                                formatter: numberFormatter
                            )
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .focused($weightFocused)
                            .onChange(of: settings.weightKg) { _ in
                                validateWeight()
                            }
                        }

                        if let error = weightError {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                }

                // MARK: - Dane (Export / Import)
                Section(header: Text("Dane")) {
                    Button {
                        prepareCSV()
                        showExporter = true
                    } label: {
                        Label("Eksportuj CSV", systemImage: "square.and.arrow.up")
                    }

                    Button {
                        showImporter = true
                    } label: {
                        Label("Importuj CSV", systemImage: "square.and.arrow.down")
                    }
                }
            }
            .navigationTitle("Ustawienia")
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Gotowe") {
                        if weightError == nil {
                            weightFocused = false
                        }
                    }
                    .disabled(weightError != nil)
                }
            }
            // MARK: - File Exporter
            .fileExporter(
                isPresented: $showExporter,
                document: exportDocument ?? CSVDocument(text: ""),
                contentType: .commaSeparatedText,
                defaultFilename: "aktywnosci"
            ) { result in
                switch result {
                case .success:
                    print("CSV zapisany")
                case .failure(let error):
                    print("Błąd zapisu CSV:", error)
                }
            }
            // MARK: - File Importer
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.commaSeparatedText],
                allowsMultipleSelection: false
            ) { result in
                handleImport(result)
            }
            // MARK: - Zapis zmian kolorów na bieżąco
            .onChange(of: settings.stepsColor) { _ in settings.save() }
            .onChange(of: settings.distanceColor) { _ in settings.save() }
            .onChange(of: settings.caloriesColor) { _ in settings.save() }
            .onChange(of: settings.currentTimeLineColor) { _ in settings.save() }
        }
    }

    // MARK: - Import CSV z merge
    private func handleImport(_ result: Result<[URL], Error>) {
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                guard let url = try result.get().first else { return }
                let data = try Data(contentsOf: url)
                let csv = String(decoding: data, as: UTF8.self)
                let imported = parseCSV(csv)

                DispatchQueue.main.async {
                    // Merge z istniejącymi rekordami
                    let existingIDs = Set(self.store.activities.map { $0.id })
                    let newActivities = imported.filter { !existingIDs.contains($0.id) }
                    self.store.activities.append(contentsOf: newActivities)
                    print("Zaimportowano \(newActivities.count) nowych rekordów")
                }
            } catch {
                print("Błąd importu CSV:", error)
            }
        }
    }

    private func parseCSV(_ csv: String) -> [Activity] {
        let rows = csv.components(separatedBy: .newlines)
        guard rows.count > 1 else { return [] }

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

        var imported: [Activity] = []

        for row in rows.dropFirst() {
            let columns = row.components(separatedBy: ",")
            if columns.count < 4 { continue }

            guard
                let date = formatter.date(from: columns[0]),
                let steps = Int(columns[1]),
                let distance = Double(columns[2]),
                let calories = Double(columns[3])
            else { continue }

            imported.append(
                Activity(
                    date: date,
                    steps: steps,
                    distance: distance,
                    duration: 0,
                    calories: calories,
                    route: []
                )
            )
        }

        return imported
    }

    // MARK: - Walidacja wagi
    private func validateWeight() {
        if settings.weightKg < 5 {
            weightError = "Minimalna waga to 5 kg"
        } else if settings.weightKg > 700 {
            weightError = "Maksymalna waga to 700 kg"
        } else {
            weightError = nil
        }
    }

    private var numberFormatter: NumberFormatter {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = 1
        return f
    }

    // MARK: - Przygotowanie CSV
    private func prepareCSV() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

        var csv = "Data,Kroki,Dystans,Kalorie\n"
        for activity in store.activities {
            csv.append("\(formatter.string(from: activity.date)),\(activity.steps),\(activity.distance),\(activity.calories)\n")
        }

        exportDocument = CSVDocument(text: csv)
    }
}
