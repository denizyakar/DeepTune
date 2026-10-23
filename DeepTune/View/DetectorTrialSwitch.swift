#if DEBUG
import SwiftUI

/// Debug-only control for a blind detector trial, kept for comparing YIN with
/// ptrack again on a device. Nothing shows it. To run a trial, hold a
/// `DetectorTrial` in TunerView's state, overlay this over the header title
/// (`.overlay(alignment: .top)`, offset right of centre to clear the selectors)
/// and pass `trial.detector` to `session.setPitchDetector` on change.
/// Strings are verbatim so they stay out of the string catalog.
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
