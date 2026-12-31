import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settings: GameSettings
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            Form {
                Section("Графика") { Picker("Пресет", selection: Binding(get: { settings.graphicsPreset }, set: { settings.graphicsPreset = $0; SoundManager.shared.playUI("switch1") })) { ForEach(GameConfig.GraphicsPreset.allCases) { Text($0.rawValue).tag($0) } }.pickerStyle(.segmented) }
                Section("Управление") { Picker("Схема", selection: Binding(get: { settings.controlMode }, set: { settings.controlMode = $0; SoundManager.shared.playUI("switch1") })) { ForEach(GameConfig.ControlMode.allCases, id: \.self) { Text($0.rawValue).tag($0) } }.pickerStyle(.segmented); HStack { Text("Чувствительность"); Slider(value: $settings.sensitivity, in: 0.25...1.0); Text(String(format: "%.0f%%", settings.sensitivity * 100)).monospacedDigit() } }
                Section("Звук и вибрация") { HStack { Text("Громкость"); Slider(value: $settings.masterVolume, in: 0...1) }; Toggle("Виброотклик", isOn: $settings.hapticsEnabled) }
                Section { Text("Настройки применяются к следующему игровому экрану. Низкая графика ограничивает частоту до 30 FPS, уменьшает снег, дальность прорисовки и длину следов.").font(.footnote).foregroundStyle(.secondary) }
            }.navigationTitle("Настройки").toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Готово") { dismiss() } } }
        }
    }
}
