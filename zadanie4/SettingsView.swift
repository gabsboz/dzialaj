//
//  SettingsView.swift
//  zadanie4
//

import SwiftUI
import UniformTypeIdentifiers

// Prosty dokument CSV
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

    var body: some View {
        NavigationView {
            Form {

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

                // MARK: - Eksport
                Section(header: Text("Eksport danych")) {
                    Button {
                        prepareCSV()
                        showExporter = true
                    } label: {
                        Label("Zapisz do Plików (CSV)", systemImage: "square.and.arrow.up")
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
        }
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

    // MARK: - Formatter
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
            let row = "\(formatter.string(from: activity.date)),\(activity.steps),\(activity.distance),\(activity.calories)\n"
            csv.append(row)
        }

        exportDocument = CSVDocument(text: csv)
    }
}
