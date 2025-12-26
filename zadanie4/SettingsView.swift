import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings: UserSettings
    @ObservedObject var store: ActivityStore
    
    @State private var showExportAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Cel dzienny")) {
                    Stepper(value: $settings.dailyStepGoal, in: 1000...50000, step: 500) {
                        Text("Cel kroków: \(settings.dailyStepGoal)")
                    }
                }
                
                Section(header: Text("Masa ciała")) {
                    HStack {
                        Text("Waga (kg)")
                        Spacer()
                        TextField("70", value: $settings.weightKg, formatter: NumberFormatter())
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
                
                Section(header: Text("Eksport danych")) {
                    Button("Eksportuj do CSV") {
                        exportCSV()
                        showExportAlert = true
                    }
                }
            }
            .navigationTitle("Ustawienia")
            .alert(isPresented: $showExportAlert) {
                Alert(title: Text("Gotowe"), message: Text("Dane wyeksportowane do CSV"), dismissButton: .default(Text("OK")))
            }
        }
    }
    
    func exportCSV() {
        let activities = store.activities
        var csvText = "Data,Kroki,Dystans,Kalorie\n"
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        for activity in activities {
            let row = "\(formatter.string(from: activity.date)),\(activity.steps),\(activity.distance),\(activity.calories)\n"
            csvText.append(contentsOf: row)
        }
        
        let fileName = "export.csv"
        if let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            let fileURL = dir.appendingPathComponent(fileName)
            do {
                try csvText.write(to: fileURL, atomically: true, encoding: .utf8)
                print("Saved CSV to: \(fileURL)")
            } catch {
                print("Error saving CSV: \(error)")
            }
        }
    }
}
