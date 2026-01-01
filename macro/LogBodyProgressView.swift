import SwiftUI
import SwiftData

struct LogBodyProgressView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var selectedDate = Date()
    @State private var feelingScore: Int = 5
    @State private var selectedProgressParts: Set<BodyPart> = []
    @State private var selectedImprovementParts: Set<BodyPart> = []
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                    .onTapGesture {
                        hideKeyboard()
                    }

                ScrollView {
                    VStack(spacing: 32) {
                        // Date Picker
                        VStack(alignment: .leading, spacing: 12) {
                            Text("date")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.gray)

                            DatePicker(
                                "",
                                selection: $selectedDate,
                                displayedComponents: [.date]
                            )
                            .datePickerStyle(.compact)
                            .labelsHidden()
                            .colorScheme(.dark)
                            .tint(.white)
                        }

                        // Feeling Score
                        VStack(alignment: .leading, spacing: 16) {
                            Text("how big are you feeling?")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)

                            VStack(spacing: 16) {
                                HStack {
                                    Text("1")
                                        .font(.system(size: 14, weight: .regular))
                                        .foregroundColor(.gray)

                                    Slider(value: Binding(
                                        get: { Double(feelingScore) },
                                        set: { feelingScore = Int($0) }
                                    ), in: 1...10, step: 1)
                                    .tint(.white)

                                    Text("10")
                                        .font(.system(size: 14, weight: .regular))
                                        .foregroundColor(.gray)
                                }

                                Text("\(feelingScore)/10")
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .padding(20)
                            .background(Color(white: 0.08))
                            .cornerRadius(16)
                        }

                        // Progress Body Parts
                        VStack(alignment: .leading, spacing: 16) {
                            Text("making progress on")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)

                            Text("select body parts that are improving")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.gray)

                            FlowLayout(spacing: 12) {
                                ForEach(BodyPart.allCases, id: \.self) { part in
                                    BodyPartSelectionButton(
                                        bodyPart: part,
                                        isSelected: selectedProgressParts.contains(part),
                                        color: Color.green.opacity(0.3)
                                    ) {
                                        toggleProgressPart(part)
                                    }
                                }
                            }
                        }

                        // Needs Improvement Body Parts
                        VStack(alignment: .leading, spacing: 16) {
                            Text("needs improvement")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)

                            Text("select body parts that need work")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.gray)

                            FlowLayout(spacing: 12) {
                                ForEach(BodyPart.allCases, id: \.self) { part in
                                    BodyPartSelectionButton(
                                        bodyPart: part,
                                        isSelected: selectedImprovementParts.contains(part),
                                        color: Color.orange.opacity(0.3)
                                    ) {
                                        toggleImprovementPart(part)
                                    }
                                }
                            }
                        }

                        // Notes
                        VStack(alignment: .leading, spacing: 12) {
                            Text("notes (optional)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.gray)

                            TextEditor(text: $notes)
                                .font(.system(size: 16, weight: .regular))
                                .foregroundColor(.white)
                                .frame(height: 100)
                                .padding(12)
                                .background(Color(white: 0.15))
                                .cornerRadius(12)
                                .scrollContentBackground(.hidden)
                        }

                        Button(action: saveProgress) {
                            Text("save progress")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(Color.white)
                                .cornerRadius(16)
                        }
                    }
                    .padding(24)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("body progress")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                }

                ToolbarItem(placement: .navigationBarLeading) {
                    Button("cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }

    private func toggleProgressPart(_ part: BodyPart) {
        if selectedProgressParts.contains(part) {
            selectedProgressParts.remove(part)
        } else {
            selectedProgressParts.insert(part)
            selectedImprovementParts.remove(part)
        }
    }

    private func toggleImprovementPart(_ part: BodyPart) {
        if selectedImprovementParts.contains(part) {
            selectedImprovementParts.remove(part)
        } else {
            selectedImprovementParts.insert(part)
            selectedProgressParts.remove(part)
        }
    }

    private func saveProgress() {
        let entry = BodyProgressEntry(
            date: selectedDate,
            feelingScore: feelingScore,
            progressBodyParts: Array(selectedProgressParts),
            needImprovementBodyParts: Array(selectedImprovementParts),
            notes: notes
        )

        modelContext.insert(entry)
        try? modelContext.save()
        dismiss()
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

struct BodyPartSelectionButton: View {
    let bodyPart: BodyPart
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: bodyPart.icon)
                    .font(.system(size: 16))

                Text(bodyPart.rawValue)
                    .font(.system(size: 16, weight: .medium))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(isSelected ? color : Color(white: 0.08))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.white.opacity(0.3) : Color.clear, lineWidth: 1)
            )
        }
    }
}

// Flow Layout for wrapping buttons
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.frames[index].minX, y: bounds.minY + result.frames[index].minY), proposal: .unspecified)
        }
    }

    struct FlowResult {
        var frames: [CGRect] = []
        var size: CGSize = .zero

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var lineHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)

                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += lineHeight + spacing
                    lineHeight = 0
                }

                frames.append(CGRect(x: x, y: y, width: size.width, height: size.height))
                lineHeight = max(lineHeight, size.height)
                x += size.width + spacing
            }

            self.size = CGSize(width: maxWidth, height: y + lineHeight)
        }
    }
}
