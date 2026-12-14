//
//  OnboardingView.swift
//  BDKSwiftExampleWallet
//
//  Created by Matthew Ramsden on 5/23/23.
//

import BitcoinDevKit
import BitcoinUI
import CodeScanner
import SwiftUI

struct OnboardingView: View {
    @AppStorage("isOnboarding") var isOnboarding: Bool?
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var showingOnboardingViewErrorAlert = false
    @State private var showingImportView = false
    @State private var showingScanner = false
    let pasteboard = UIPasteboard.general
    @State private var animateContent = false
    private static let scrollContentID = "scrollContent"

    var body: some View {
        // Compact sizes on a short scene (iPhone SE, iPhone Duo). The scene's
        // height is read here, not kept in state, so the first frame is already
        // the right size. It follows folds and rotation.
        GeometryReader { scene in
            content(isSmallDevice: scene.containerHeight < .compactContainerHeight)
        }
    }

    private func content(isSmallDevice: Bool) -> some View {
        ZStack {
            Color(uiColor: .systemBackground)
                .ignoresSafeArea()

            VStack {
                HStack(alignment: .center, spacing: 40) {
                    Spacer()

                    if viewModel.words.isEmpty {
                        Button {
                            showingScanner = true
                        } label: {
                            Image(systemName: "qrcode.viewfinder")
                                .transition(.symbolEffect(.disappear))
                        }
                        .tint(.secondary)
                        .font(.title)
                        .opacity(animateContent ? 1 : 0)
                        .offset(x: animateContent ? 0 : 100)
                        .animation(
                            .spring(response: 0.6, dampingFraction: 0.7).delay(1.2),
                            value: animateContent
                        )

                        Button {
                            if let clipboardContent = UIPasteboard.general.string {
                                viewModel.words = clipboardContent
                            }
                        } label: {
                            Image(systemName: "arrow.down.square")
                                .contentTransition(.symbolEffect(.replace))
                        }
                        .tint(.secondary)
                        .font(.title)
                        .opacity(animateContent ? 1 : 0)
                        .offset(x: animateContent ? 0 : 100)
                        .animation(
                            .spring(response: 0.6, dampingFraction: 0.7).delay(1.3),
                            value: animateContent
                        )
                    } else {
                        Button {
                            viewModel.words = ""
                        } label: {
                            Image(systemName: "clear")
                                .contentTransition(.symbolEffect(.replace))
                        }
                        .tint(.primary)
                        .font(.title)
                    }
                }
                .padding()

                // The middle scrolls when the scene is too short (iPhone Duo
                // open or closed, large text), so the top buttons and
                // Create Wallet always stay on screen.
                GeometryReader { geometry in
                    ScrollViewReader { scrollProxy in
                        ScrollView {
                            VStack {
                                Spacer()

                                VStack(spacing: isSmallDevice ? 5 : 25) {
                                    Image(systemName: "bitcoinsign.circle")
                                        .resizable()
                                        .foregroundStyle(.secondary)
                                        .frame(
                                            width: isSmallDevice ? 40 : 100,
                                            height: isSmallDevice ? 40 : 100,
                                            alignment: .center
                                        )
                                        .scaleEffect(animateContent ? 1 : 0)
                                        .opacity(animateContent ? 1 : 0)
                                        .animation(
                                            .spring(
                                                response: 0.6,
                                                dampingFraction: 0.5,
                                                blendDuration: 0.6
                                            ),
                                            value: animateContent
                                        )

                                    Text("powered by BDK")
                                        .foregroundStyle(
                                            LinearGradient(
                                                gradient: Gradient(colors: [.secondary, .primary]),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .fontWidth(.expanded)
                                        .fontWeight(.medium)
                                        .multilineTextAlignment(.center)
                                        .padding()
                                        .opacity(animateContent ? 1 : 0)
                                        .animation(
                                            .easeOut(duration: 0.5).delay(0.6),
                                            value: animateContent
                                        )
                                }
                                .padding(.horizontal)
                                .padding(.vertical, isSmallDevice ? 0 : nil)

                                Group {
                                    Picker("Network", selection: $viewModel.selectedNetwork) {
                                        Text("Signet").tag(Network.signet)
                                        Text("Testnet").tag(Network.testnet)
                                        Text("Testnet4").tag(Network.testnet4)
                                    }
                                    .pickerStyle(.automatic)
                                    .tint(.primary)
                                    .accessibilityLabel("Select Bitcoin Network")
                                    .opacity(animateContent ? 1 : 0)
                                    .animation(
                                        .easeOut(duration: 0.5).delay(1.5),
                                        value: animateContent
                                    )

                                    Picker("Client", selection: $viewModel.selectedClientType) {
                                        Text("Esplora").tag(BlockchainClientType.esplora)
                                        if viewModel.selectedNetwork == .signet {
                                            Text("Kyoto").tag(BlockchainClientType.kyoto)
                                        }
                                    }
                                    .pickerStyle(.automatic)
                                    .tint(.primary)
                                    .accessibilityLabel("Select Client Type")
                                    .opacity(animateContent ? 1 : 0)
                                    .animation(
                                        .easeOut(duration: 0.5).delay(1.5),
                                        value: animateContent
                                    )

                                    if viewModel.selectedClientType == .esplora {
                                        Picker("Esplora Server", selection: $viewModel.selectedURL)
                                        {
                                            ForEach(viewModel.availableURLs, id: \.self) { url in
                                                Text(
                                                    url.replacingOccurrences(
                                                        of: "https://",
                                                        with: ""
                                                    ).replacingOccurrences(
                                                        of: "http://",
                                                        with: ""
                                                    )
                                                )
                                                .tag(url)
                                            }
                                        }
                                        .pickerStyle(.automatic)
                                        .tint(.primary)
                                        .opacity(animateContent ? 1 : 0)
                                        .animation(
                                            .easeOut(duration: 0.5).delay(1.5),
                                            value: animateContent
                                        )
                                    }

                                    // The system menu picker wraps "BIP86 (Taproot)" onto two
                                    // lines in a wide scene (the open iPhone Duo), so this one
                                    // draws the same label itself, on one line.
                                    Menu {
                                        Picker(
                                            "Address Type",
                                            selection: $viewModel.selectedAddressType
                                        ) {
                                            ForEach(AddressType.allCases, id: \.self) { type in
                                                Text(type.displayName).tag(type)
                                            }
                                        }
                                    } label: {
                                        HStack(spacing: 4) {
                                            // One line, shrinking only when the
                                            // text is too wide for the screen.
                                            Text(viewModel.selectedAddressType.displayName)
                                                .lineLimit(1)
                                                .minimumScaleFactor(0.5)
                                            Image(systemName: "chevron.up.chevron.down")
                                                .font(.footnote.weight(.medium))
                                        }
                                        // Same height as the system pickers above it.
                                        .padding(.vertical, 6)
                                        .padding(.horizontal)
                                    }
                                    .tint(.primary)
                                    .accessibilityLabel("Select Address Type")
                                    .accessibilityValue(
                                        viewModel.selectedAddressType.displayName
                                    )
                                    .opacity(animateContent ? 1 : 0)
                                    .animation(
                                        .easeOut(duration: 0.5).delay(1.5),
                                        value: animateContent
                                    )
                                }

                                if !viewModel.words.isEmpty {
                                    if viewModel.isDescriptor || viewModel.isXPub {
                                        Text(viewModel.words)
                                            .font(.system(.caption, design: .monospaced))
                                            .lineLimit(1)
                                            .truncationMode(.middle)
                                            .padding()
                                    } else {
                                        SeedPhraseView(
                                            words: viewModel.wordArray,
                                            preferredWordsPerRow: 2,
                                            usePaging: true,
                                            wordsPerPage: 4
                                        )
                                        .frame(
                                            height: isSmallDevice ? 150 : 200
                                        )
                                        .padding()
                                    }
                                }

                                Spacer()
                            }
                            .frame(maxWidth: .infinity, minHeight: geometry.size.height)
                            .id(Self.scrollContentID)
                        }
                        .scrollBounceBehavior(.basedOnSize)
                        .onChange(of: viewModel.words) { _, words in
                            // Bring the pasted or scanned words, at the end of the
                            // middle, into view when it is too short to show them.
                            if !words.isEmpty {
                                withAnimation {
                                    scrollProxy.scrollTo(Self.scrollContentID, anchor: .bottom)
                                }
                            }
                        }
                    }
                }

                Button(action: {
                    viewModel.createWallet()
                }) {
                    HStack {
                        if viewModel.isCreatingWallet {
                            ProgressView()
                                .scaleEffect(0.8)
                                .foregroundColor(Color(uiColor: .systemBackground))
                        }
                        Text(viewModel.isCreatingWallet ? "Creating..." : "Create Wallet")
                    }
                }
                .disabled(viewModel.isCreatingWallet)
                .buttonStyle(
                    BitcoinFilled(
                        tintColor: .primary,
                        textColor: Color(uiColor: .systemBackground),
                        isCapsule: true
                    )
                )
                .padding()
                .opacity(animateContent ? 1 : 0)
                .offset(y: animateContent ? 0 : 50)
                .animation(
                    .spring(response: 0.6, dampingFraction: 0.7).delay(1.2),
                    value: animateContent
                )
            }
        }
        .alert(isPresented: $showingOnboardingViewErrorAlert) {
            Alert(
                title: Text("Onboarding Error"),
                message: Text(viewModel.onboardingViewError?.description ?? "Unknown"),
                dismissButton: .default(Text("OK")) {
                    viewModel.onboardingViewError = nil
                    showingOnboardingViewErrorAlert = false
                }
            )
        }
        .sheet(isPresented: $showingScanner) {
            CustomScannerView(
                codeTypes: [.qr],
                completion: { result in
                    finishScanning(with: result.map(\.string))
                },
                pasteAction: {
                    if let clipboardContent = UIPasteboard.general.string,
                        !clipboardContent.isEmpty
                    {
                        finishScanning(with: .success(clipboardContent))
                    }
                },
                pasteTitle: "Paste"
            )
            // A sheet has no status bar above it, so this keeps the close
            // button clear of the sheet's rounded corner.
            .safeAreaPadding(.top, 34)
        }
        .onAppear {
            withAnimation {
                animateContent = true
            }
        }
        .onReceive(viewModel.$onboardingViewError) { error in
            showingOnboardingViewErrorAlert = (error != nil)
        }
    }

    /// Takes the scanner sheet's result, from the camera or from Paste, and closes
    /// the sheet. Only the first result counts: the camera keeps scanning until
    /// the sheet has gone, and a late scan must not replace what was accepted.
    private func finishScanning(with result: Result<String, ScanError>) {
        guard showingScanner else { return }
        showingScanner = false

        switch result {
        case .success(let words):
            viewModel.words = words
        case .failure(let error):
            viewModel.onboardingViewError = .generic(
                message: error.localizedDescription
            )
        }
    }
}

#if DEBUG
    #Preview("OnboardingView - en") {
        OnboardingView(viewModel: .init(bdkClient: .mock))
    }
#endif
