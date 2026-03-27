import SwiftUI

struct VoteView: View {
    @StateObject private var vm = VoteViewModel()

    var body: some View {
        ZStack {
            backgroundView
            VStack(spacing: 0) {
                Spacer()
                titleSection
                    .padding(.bottom, AppSpacing.xl)
                warBarSection
                    .padding(.horizontal, AppSpacing.lg)
                Spacer()
                voteButtonsSection
                    .padding(.horizontal, AppSpacing.lg)
                    .padding(.bottom, AppSpacing.lg)
                statusSection
                    .padding(.horizontal, AppSpacing.lg)
                    .padding(.bottom, AppSpacing.md)
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Background

    private var backgroundView: some View {
        GeometryReader { geo in
            HStack(spacing: 0) {
                Color.conCebolla
                    .opacity(0.18)
                    .frame(width: geo.size.width * vm.conCebollaPct)
                Color.sinCebolla
                    .opacity(0.18)
            }
        }
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 0.8), value: vm.conCebollaPct)
    }

    // MARK: - Title

    private var titleSection: some View {
        VStack(spacing: AppSpacing.xs) {
            Text("La Guerra de la Tortilla")
                .font(.system(size: 26, weight: .black, design: .rounded))
                .multilineTextAlignment(.center)
            Text("Con cebolla vs Sin cebolla")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .padding(.top, AppSpacing.xl)
    }

    // MARK: - War Bar

    private var warBarSection: some View {
        VStack(spacing: AppSpacing.md) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("\(vm.conCebolla)")
                        .font(.system(size: 60, weight: .black, design: .rounded))
                        .foregroundStyle(Color.conCebolla)
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.4), value: vm.conCebolla)
                    Text("Con Cebolla")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.conCebolla)
                }

                Spacer()

                Text("VS")
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundStyle(.secondary)
                    .padding(.bottom, AppSpacing.sm)

                Spacer()

                VStack(alignment: .trailing, spacing: AppSpacing.xs) {
                    Text("\(vm.sinCebolla)")
                        .font(.system(size: 60, weight: .black, design: .rounded))
                        .foregroundStyle(Color.sinCebolla)
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.4), value: vm.sinCebolla)
                    Text("Sin Cebolla")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.sinCebolla)
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.sinCebolla)

                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.conCebolla)
                        .frame(width: max(8, geo.size.width * vm.conCebollaPct))

                    Rectangle()
                        .fill(Color.white.opacity(0.5))
                        .frame(width: 2)
                        .offset(x: geo.size.width / 2 - 1)
                }
            }
            .frame(height: 28)
            .animation(.spring(response: 0.5, dampingFraction: 0.75), value: vm.conCebollaPct)

            Text(vm.winnerText)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .center)
                .animation(.none, value: vm.winnerText)
        }
    }

    // MARK: - Vote Buttons

    private var voteButtonsSection: some View {
        HStack(spacing: AppSpacing.md) {
            VoteButton(
                title: "Con\nCebolla",
                color: .conCebolla,
                isSelected: vm.lastVote == "con_cebolla"
            ) {
                vm.vote(choice: "con_cebolla")
            }

            VoteButton(
                title: "Sin\nCebolla",
                color: .sinCebolla,
                isSelected: vm.lastVote == "sin_cebolla"
            ) {
                vm.vote(choice: "sin_cebolla")
            }
        }
    }

    // MARK: - Status

    private var statusSection: some View {
        HStack {
            Circle()
                .fill(vm.isConnected ? Color.green : Color.orange)
                .frame(width: 8, height: 8)
            Text(vm.isConnected ? "En tiempo real" : "Conectando...")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
            Spacer()
            if vm.total > 0 {
                Text("\(vm.total) votos")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .contentTransition(.numericText())
                    .animation(.spring(), value: vm.total)
            }
        }
    }
}

// MARK: - VoteButton

struct VoteButton: View {
    let title: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity, minHeight: 110)
                .background(
                    RoundedRectangle(cornerRadius: 22)
                        .fill(color.opacity(isSelected ? 1.0 : 0.70))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .strokeBorder(Color.white.opacity(isSelected ? 0.85 : 0), lineWidth: 3)
                )
                .scaleEffect(isSelected ? 1.05 : 1.0)
        }
        .buttonStyle(BouncyButtonStyle())
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
    }
}

struct BouncyButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.91 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.5), value: configuration.isPressed)
    }
}

#Preview {
    VoteView()
}
