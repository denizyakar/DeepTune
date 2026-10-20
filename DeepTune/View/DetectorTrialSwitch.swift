#if DEBUG
import SwiftUI

/// Debug-only control for the blind detector trial. Strings are verbatim so
/// they stay out of the string catalog.
struct DetectorTrialSwitch: View {
    @Bindable var trial: DetectorTrial

    var body: some View {
        VStack(spacing: 4) {
            Picker(selection: $trial.choice) {
                ForEach(DetectorTrial.Choice.allCases, id: \.self) { choice in
                    Text(verbatim: choice.rawValue)
                }
            } label: {
                Text(verbatim: "Detector")
            }
            .pickerStyle(.segmented)
            .frame(width: 100)

            Text(verbatim: trial.isRevealed ? trial.mapping : "Hold to reveal")
                .font(.caption2)
                .foregroundStyle(AppTheme.textSecondary)
                .onLongPressGesture(minimumDuration: 1, perform: trial.reveal)
        }
        .padding(6)
        .background(.ultraThinMaterial, in: .rect(cornerRadius: 12))
    }
}

#Preview {
    DetectorTrialSwitch(trial: DetectorTrial())
}
#endif
