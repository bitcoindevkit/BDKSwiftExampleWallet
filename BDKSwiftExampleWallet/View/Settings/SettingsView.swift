//
//  SettingsView.swift
//  BDKSwiftExampleWallet
//
//  Created by Matthew Ramsden on 1/24/24.
//

import BitcoinUI
import SwiftUI

struct SettingsView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: SettingsViewModel
    @State private var isSeedPresented = false
    @State private var showingDeleteSeedConfirmation = false
    @State private var showingShowSeedConfirmation = false
    // The recovery sheet's medium detent is too short for the seed grid on a
    // short scene (iPhone SE, iPhone Duo), so those get the large detent only.
    @State private var isShortContainer = false
    private var isKyotoClient: Bool {
        viewModel.bdkClient.getClientType() == .kyoto
    }

    var body: some View {

        NavigationStack {

            HStack {
                Text("Profile".uppercased())
                    .font(.body)
                    .padding()
                Spacer()
            }
            .padding(.horizontal, 10.0)
            .padding(.top, 40.0)
            .padding(.bottom, -40.0)
            .foregroundStyle(.secondary)

            Form {

                Section(header: Text("Network")) {
                    if let network = viewModel.network, let url = viewModel.esploraURL {
                        Text(
                            "\(network.capitalized) • \(url.replacingOccurrences(of: "https://", with: "").replacingOccurrences(of: "http://", with: ""))"
                        )
                        .foregroundStyle(.primary)
                    } else {
                        HStack {
                            Text("No Network")
                        }
                    }
                }
                .listRowBackground(
                    colorScheme == .light ? Color.gray.opacity(0.1) : Color.black.opacity(0.2)
                )

                Section(header: Text("Address Type")) {
                    if let addressType = viewModel.addressType {
                        Text(addressType.displayName)
                            .foregroundStyle(.primary)
                    } else {
                        Text("Unknown")
                            .foregroundStyle(.secondary)
                    }
                }
                .listRowBackground(
                    colorScheme == .light ? Color.gray.opacity(0.1) : Color.black.opacity(0.2)
                )

                if !isKyotoClient {
                    Section(header: Text("Wallet")) {
                        Button {
                            Task {
                                await viewModel.fullScanWithProgress()
                            }
                        } label: {
                            Text("Full Scan")
                        }
                        .foregroundStyle(Color.bitcoinOrange)
                        if viewModel.walletSyncState == .syncing {
                            Text("\(viewModel.inspectedScripts)")
                                .contentTransition(.numericText())
                                .foregroundStyle(.primary)
                                .animation(.easeInOut, value: viewModel.inspectedScripts)
                        }
                    }
                    .listRowBackground(
                        colorScheme == .light ? Color.gray.opacity(0.1) : Color.black.opacity(0.2)
                    )
                }

                Section(header: Text("Danger Zone")) {
                    Button {
                        showingShowSeedConfirmation = true
                    } label: {
                        Text(String(localized: "Show Wallet"))
                            .foregroundStyle(.red)
                    }
                }
                .listRowBackground(
                    colorScheme == .light ? Color.gray.opacity(0.1) : Color.black.opacity(0.2)
                )

                Section(header: Text("Destructive Zone")) {
                    Button {
                        showingDeleteSeedConfirmation = true
                    } label: {
                        HStack {
                            Text(String(localized: "Delete Wallet"))
                                .foregroundStyle(.red)
                        }
                    }
                }
                .listRowBackground(
                    colorScheme == .light ? Color.gray.opacity(0.1) : Color.black.opacity(0.2)
                )

            }
            .background(Color(uiColor: UIColor.systemBackground))
            .scrollContentBackground(.hidden)
            .listRowSeparator(.hidden)
            .onAppear {
                viewModel.getNetwork()
                viewModel.getEsploraUrl()
            }
            .padding(.top, 40.0)

        }
        .onContainerHeight(below: .compactContainerHeight) { isShort in
            isShortContainer = isShort
        }
        .sheet(isPresented: $isSeedPresented) {
            WalletRecoverySheet()
                .presentationDetents(isShortContainer ? [.large] : [.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .alert(
            "Are you sure you want to view the seed?",
            isPresented: $showingShowSeedConfirmation
        ) {
            Button("Yes", role: .destructive) {
                isSeedPresented = true
            }
            Button("No", role: .cancel) {}
        }
        .alert(
            "Are you sure you want to delete the seed?",
            isPresented: $showingDeleteSeedConfirmation
        ) {
            Button("Yes", role: .destructive) {
                viewModel.delete()
                dismiss()
            }
            Button("No", role: .cancel) {}
        }
        .alert(isPresented: $viewModel.showingSettingsViewErrorAlert) {
            Alert(
                title: Text("Settings Error"),
                message: Text(viewModel.settingsError?.description ?? "Unknown"),
                dismissButton: .default(Text("OK")) {
                    viewModel.settingsError = nil
                }
            )
        }
    }
}

/// Owns the recovery sheet's model for as long as the sheet is open. A redraw of
/// Settings (a resize or a sync update) does not swap in a new, empty one, and
/// the seed is released when the sheet closes.
private struct WalletRecoverySheet: View {
    @State private var viewModel = WalletRecoveryViewModel()

    var body: some View {
        WalletRecoveryView(viewModel: viewModel)
    }
}

#if DEBUG
    #Preview {
        SettingsView(
            viewModel: .init(
                bdkClient: .mock
            )
        )
    }
#endif
