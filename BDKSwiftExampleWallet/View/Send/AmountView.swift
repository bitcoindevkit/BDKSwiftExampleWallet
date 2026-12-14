//
//  AmountView.swift
//  BDKSwiftExampleWallet
//
//  Created by Matthew Ramsden on 9/15/23.
//

import BitcoinUI
import SwiftUI

struct AmountView: View {
    @Bindable var viewModel: AmountViewModel
    @Binding var navigationPath: NavigationPath
    @State var numpadAmount = "0"
    let address: String

    // Three keys plus two half-key gaps across; four keys plus three gaps down.
    private static let numpadRowSpacingRatio: CGFloat = 0.1
    private static let numpadColumnUnits: CGFloat = 4
    private static let numpadRowUnits: CGFloat = 4 + 3 * numpadRowSpacingRatio
    // The smallest key that is still a comfortable tap target.
    private static let minimumKeySize: CGFloat = 44

    var body: some View {

        ZStack {
            Color(uiColor: .systemBackground)

            AmountLayout(minimumPadHeight: Self.minimumKeySize * Self.numpadRowUnits) {
                VStack(spacing: 4) {
                    Text("\(numpadAmount.formattedWithSeparator) sats")
                        .textStyle(BitcoinTitle1())
                        .contentTransition(.numericText())
                        .animation(.default, value: numpadAmount)
                    if let balance = viewModel.balanceTotal {
                        Text("\(balance.delimiter) total")
                            .fontWeight(.semibold)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                    }
                    if let balance = viewModel.balanceConfirmed {
                        Text("\(balance.delimiter) confirmed")
                            .fontWeight(.semibold)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                    }
                }

                GeometryReader { geometry in
                    // Size keys from both dimensions so all four rows fit
                    // in whatever space the scene gives the pad.
                    let buttonSize = min(
                        geometry.size.width / Self.numpadColumnUnits,
                        geometry.size.height / Self.numpadRowUnits
                    )
                    VStack(spacing: buttonSize * Self.numpadRowSpacingRatio) {
                        numpadRow(["1", "2", "3"], buttonSize: buttonSize)
                        numpadRow(["4", "5", "6"], buttonSize: buttonSize)
                        numpadRow(["7", "8", "9"], buttonSize: buttonSize)
                        numpadRow([" ", "0", "<"], buttonSize: buttonSize)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .aspectRatio(
                    Self.numpadColumnUnits / Self.numpadRowUnits,
                    contentMode: .fit
                )

                VStack {

                    Button {
                        navigationPath.append(
                            NavigationDestination.fee(amount: numpadAmount, address: address)
                        )
                    } label: {
                        Label(
                            title: { Text("Next") },
                            icon: { Image(systemName: "arrow.right") }
                        )
                        .labelStyle(.iconOnly)
                    }
                    .buttonStyle(
                        BitcoinOutlined(
                            width: 100,
                            tintColor: .primary,
                            isCapsule: true
                        )
                    )

                }

            }
            .padding()
            .task {
                viewModel.getBalance()
            }
        }
        .onChange(of: navigationPath) { oldPath, newPath in
            if newPath.isEmpty {
                numpadAmount = "0"
            }
        }
        .alert(isPresented: $viewModel.showingAmountViewErrorAlert) {
            Alert(
                title: Text("Amount Error"),
                message: Text(viewModel.amountViewError?.description ?? "Unknown"),
                dismissButton: .default(Text("OK")) {
                    viewModel.amountViewError = nil
                }
            )
        }

    }

}

extension AmountView {
    func numpadRow(_ characters: [String], buttonSize: CGFloat) -> some View {
        HStack(spacing: buttonSize / 2) {
            ForEach(characters, id: \.self) { character in
                NumpadButton(numpadAmount: $numpadAmount, character: character)
                    .frame(width: buttonSize, height: buttonSize)
            }
        }
    }
}

struct NumpadButton: View {
    @Binding var numpadAmount: String
    var character: String

    var body: some View {
        Button {
            if character == "<" {
                if numpadAmount.count > 1 {
                    numpadAmount.removeLast()
                } else {
                    numpadAmount = "0"
                }
            } else if character == " " {
                return
            } else {
                if numpadAmount == "0" {
                    numpadAmount = character
                } else {
                    numpadAmount.append(character)
                }
            }
        } label: {
            // The whole key takes the tap, not only the digit.
            Text(character).textStyle(BitcoinTitle3())
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
        }
    }
}

/// Stacks the amount, the number pad and the Next button, and shares out the
/// height around them.
///
/// With room to spare it matches a `VStack(spacing: 50)` with a spacer above the
/// amount and one below the pad. When the height runs short (a small scene, or a
/// large text size) the gaps close up first. The keys only go under their minimum
/// size once the gaps have no more to give, and nothing is pushed off screen.
private struct AmountLayout: Layout {
    /// The pad height at which every key is still a full tap target.
    let minimumPadHeight: CGFloat

    // Above the amount, between the amount and the pad, between the pad and the
    // button: the stack's 50pt spacing plus its two spacers' 8pt minimum.
    private static let gaps: [CGFloat] = [58, 50, 108]
    private static let minimumGapScale: CGFloat = 0.25

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        guard subviews.count == 3 else { return }
        let (amount, pad, next) = (subviews[0], subviews[1], subviews[2])

        // The amount and the button are measured first and keep their full size.
        let fullWidth = ProposedViewSize(width: bounds.width, height: nil)
        let amountHeight = amount.sizeThatFits(fullWidth).height
        let nextHeight = next.sizeThatFits(fullWidth).height
        let room = bounds.height - amountHeight - nextHeight

        // Scale the gaps down only as far as the pad needs to keep its minimum.
        let gapTotal = Self.gaps.reduce(0, +)
        let padFloor = fittedHeight(of: pad, width: bounds.width, within: minimumPadHeight)
        let gapScale = min(max((room - padFloor) / gapTotal, Self.minimumGapScale), 1)

        // The pad takes what is left. Height it cannot use, because its width
        // limits it, is split above the amount and below the pad.
        let padSlot = max(room - gapTotal * gapScale, 0)
        let padHeight = fittedHeight(of: pad, width: bounds.width, within: padSlot)
        let spare = (padSlot - padHeight) / 2

        var y = bounds.minY + Self.gaps[0] * gapScale + spare
        amount.place(at: CGPoint(x: bounds.midX, y: y), anchor: .top, proposal: fullWidth)

        y += amountHeight + Self.gaps[1] * gapScale
        pad.place(
            at: CGPoint(x: bounds.midX, y: y),
            anchor: .top,
            proposal: ProposedViewSize(width: bounds.width, height: padHeight)
        )

        y += padHeight + Self.gaps[2] * gapScale + spare
        next.place(at: CGPoint(x: bounds.midX, y: y), anchor: .top, proposal: fullWidth)
    }

    private func fittedHeight(
        of pad: LayoutSubview,
        width: CGFloat,
        within height: CGFloat
    ) -> CGFloat {
        pad.sizeThatFits(ProposedViewSize(width: width, height: height)).height
    }
}

#if DEBUG
    #Preview {
        AmountView(
            viewModel: .init(bdkClient: .mock),
            navigationPath: .constant(NavigationPath()),
            address: "address"
        )
    }
#endif
