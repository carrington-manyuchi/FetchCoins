//
//  ContentView.swift
//  FetchCoins
//
//  Created by Manyuchi, Carrington C on 2025/08/03.
// How to Network like a PRO
/// Professional networking techniques
/// 1. Pagination
/// 2. Refreshbility
/// 3. Error Handling
/// 4. Asynchronous code
///

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ContentViewModel()
    @State private var showAlert: Bool = false
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.coins) { coin in
                    CoinRowView(coin: coin)
                }
            }
            .refreshable {
                viewModel.handleRefresh()
            }
            .onReceive(viewModel.$error, perform: { error in
                if error != nil {
                    showAlert.toggle()
                }
            })
            .alert(isPresented: $showAlert, content: {
                Alert(title: Text("Error"), message: Text(viewModel.error?.localizedDescription  ?? ""), primaryButton: .cancel(), secondaryButton: .destructive(Text("OK")))
            })
            .navigationTitle("Live Prices")
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
