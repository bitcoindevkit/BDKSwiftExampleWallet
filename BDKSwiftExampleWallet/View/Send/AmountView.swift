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

    var body: some View {

        ZStack {
            Color(uiColor: .systemBackground)

            VStack(spacing: 50) {
                Spacer()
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
                // Sized before the pad so the balance lines keep their full
                // size and only shrink when the text itself is too wide.
                .layoutPriority(2)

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
                .layoutPriority(1)

                Spacer()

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
            Text(character).textStyle(BitcoinTitle3())
        }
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
