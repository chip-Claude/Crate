import SwiftUI

@main
struct CrateApp: App {
    @StateObject private var store = CrateStore()

    var body: some Scene {
        WindowGroup {
            CompanyListView()
                .environmentObject(store)
        }
    }
}
