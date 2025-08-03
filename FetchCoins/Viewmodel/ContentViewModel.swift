//
//  ContentViewModel.swift
//  FetchCoins
//
//  Created by Manyuchi, Carrington C on 2025/08/03.
//

import Foundation

class ContentViewModel: ObservableObject {
    @Published var coins = [Coin]()
    @Published var error: Error?
    
    private let pageLimit = 20
    private var page = 0

    
    let BASE_URL = "https://api.coingecko.com/api/v3/coins/markets"
    
    var urlString: String {
        return  "\(BASE_URL)?vs_currency=usd&order=market_cap_desc&per_page=100&page=1&price_change_percentage=24h"
    }
    
    init() {
        loadData()
    }
    
    func handleRefresh() {
        coins.removeAll()
        loadData()
    }
}

//MARK: - ASYNC / AWAIT -

extension ContentViewModel {
    @MainActor
    func FetchCoinsWithAsyncAwait() async throws {
        do {
            guard let url = URL(string: urlString) else { throw CoinError.invalidURL }
            let (data, response) = try await URLSession.shared.data(from: url)
            guard  (response as? HTTPURLResponse)?.statusCode == 200 else { throw CoinError.serverError }
            guard let coins = try? JSONDecoder().decode([Coin].self, from: data) else { throw CoinError.invalidData }
            self.coins.append(contentsOf: coins)
        } catch {
            self.error = error
        }
    }
    
    func loadData() {
        Task(priority: .medium) {
            try await FetchCoinsWithAsyncAwait()
        }
    }
}

// MARK: - URLSession

extension ContentViewModel {
    func fetchCoinsWithURLSession() {
        guard let url = URL(string: urlString) else {
            print("DEBUG: Invalid URL")
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
                        
            DispatchQueue.main.async {
                if let error = error {
                    print("DEBUG: Error \(error)")
                    return
                }
                
                guard (response as? HTTPURLResponse)?.statusCode == 200 else {
                    print("DEBUG: Server error")
                    return
                }
                
                guard let data = data else {
                    print("DEBUG: Invalid data")
                    return
                }
                
                guard let coins = try? JSONDecoder().decode([Coin].self, from: data) else {
                    print("DEBUG: Invalid data")
                    return
                }
                            
                self.coins = coins
            }
        }.resume()
    }
}
