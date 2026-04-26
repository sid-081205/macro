import SwiftUI
import SwiftData

struct AddFoodView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let settings: UserSettings

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                VStack(spacing: 24) {
                    Text("log food")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 20)

                    VStack(spacing: 16) {
                        NavigationLink(destination: PresetMealView(settings: settings, onFoodLogged: {
                            dismiss()
                        })) {
                            FoodOptionContent(
                                icon: "fork.knife",
                                title: "predefined meal",
                                description: "select from saved meals"
                            )
                        }

                        NavigationLink(destination: ManualEntryView(settings: settings, onFoodLogged: {
                            dismiss()
                        })) {
                            FoodOptionContent(
                                icon: "pencil",
                                title: "manual entry",
                                description: "enter macros manually"
                            )
                        }

                        NavigationLink(destination: BarcodeScannerView(settings: settings, onFoodLogged: {
                            dismiss()
                        })) {
                            FoodOptionContent(
                                icon: "barcode.viewfinder",
                                title: "scan barcode",
                                description: "scan product barcode"
                            )
                        }
                    }
                    .padding(.horizontal, 24)

                    Spacer()
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                    .textCase(.lowercase)
                }
            }
        }
    }
}

struct FoodOptionContent: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.white)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)

                Text(description)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.gray)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.gray)
        }
        .padding(20)
        .background(Color(white: 0.08))
        .cornerRadius(16)
    }
}
