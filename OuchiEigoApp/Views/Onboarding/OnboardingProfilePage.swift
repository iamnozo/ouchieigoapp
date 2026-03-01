import SwiftUI

struct OnboardingProfilePage: View {
    @Binding var childName: String
    @Binding var birthDate: Date
    @Binding var goalHours: Int
    @Binding var startingHours: Int

    private let hourPresets = AppConstants.goalHoursPresets
    @State private var showCustomInput = false
    @State private var customHoursText = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                Spacer(minLength: 20)

                ZStack {
                    Circle()
                        .fill(AppTheme.accent.opacity(0.1))
                        .frame(width: 90, height: 90)
                    Image(systemName: "person.crop.circle.badge.plus")
                        .font(.system(size: 44))
                        .foregroundStyle(AppTheme.accent)
                }

                VStack(spacing: 6) {
                    Text("お子さまの情報")
                        .font(.system(size: 22, weight: .heavy, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)
                    Text("成長に合わせた記録のために")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(AppTheme.textSecondary)
                }

                VStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("お名前（ニックネーム）")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(AppTheme.textSecondary)
                        TextField("例: たろう", text: $childName)
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .padding(14)
                            .background(AppTheme.background)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius, style: .continuous))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("生年月日")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(AppTheme.textSecondary)
                        DatePicker(
                            "",
                            selection: $birthDate,
                            in: ...Date(),
                            displayedComponents: .date
                        )
                        .datePickerStyle(.compact)
                        .labelsHidden()
                    }

                    pastHoursSection

                    goalSection
                }
                .padding(20)
                .background(AppTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                .padding(.horizontal, 4)

                Spacer(minLength: 20)
            }
        }
        .padding(.horizontal)
    }

    private var pastHoursSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("これまでのおうち英語（任意）")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(AppTheme.textSecondary)

            Text("アプリを使う前に積み重ねた時間があれば教えてください")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(AppTheme.textSecondary.opacity(0.7))

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 70), spacing: 8)], spacing: 8) {
                ForEach(hourPresets, id: \.self) { hours in
                    Button {
                        showCustomInput = false
                        startingHours = hours
                    } label: {
                        Text(hours == 0 ? "なし" : "\(hours)時間")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                startingHours == hours && !showCustomInput
                                    ? AppTheme.accent.opacity(0.15)
                                    : AppTheme.background
                            )
                            .foregroundStyle(
                                startingHours == hours && !showCustomInput
                                    ? AppTheme.accent
                                    : AppTheme.textSecondary
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(
                                        startingHours == hours && !showCustomInput
                                            ? AppTheme.accent.opacity(0.4)
                                            : AppTheme.textSecondary.opacity(0.1),
                                        lineWidth: 1.5
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    showCustomInput = true
                    customHoursText = startingHours > 0 ? "\(startingHours)" : ""
                } label: {
                    Text("その他")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(showCustomInput ? AppTheme.accent.opacity(0.15) : AppTheme.background)
                        .foregroundStyle(showCustomInput ? AppTheme.accent : AppTheme.textSecondary)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(
                                    showCustomInput ? AppTheme.accent.opacity(0.4) : AppTheme.textSecondary.opacity(0.1),
                                    lineWidth: 1.5
                                )
                        )
                }
                .buttonStyle(.plain)
            }

            if showCustomInput {
                HStack(spacing: 8) {
                    TextField("例: 800", text: $customHoursText)
                        .keyboardType(.numberPad)
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .padding(12)
                        .background(AppTheme.background)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius, style: .continuous))
                        .onChange(of: customHoursText) { _, newValue in
                            if let val = Int(newValue) {
                                startingHours = max(0, val)
                            }
                        }
                    Text("時間")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
        }
    }

    private var goalSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("目標時間（任意）")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(AppTheme.textSecondary)
            Stepper {
                Text("\(goalHours) 時間")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.primary)
            } onIncrement: {
                goalHours = min(goalHours + AppConstants.goalHoursStep, AppConstants.goalHoursMax)
            } onDecrement: {
                goalHours = max(goalHours - AppConstants.goalHoursStep, AppConstants.goalHoursMin)
            }
            Text("参考：おうち英語の目安は\(AppConstants.goalHoursDefault)時間と言われています")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(AppTheme.textSecondary.opacity(0.7))
        }
    }
}
