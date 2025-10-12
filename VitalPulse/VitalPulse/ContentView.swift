//
//  ContentView.swift
//  VitalPulse
//
//  Created by Francis Ibok on 12/10/2025.
//

import SwiftUI
import HealthKit
import HealthKitUI

struct ContentView: View {
    @State private var steps: Double = 0
    let healthStore = HKHealthStore()
    
    var body: some View {
        VStack(spacing: 20){
            Text("VitalPulse - Steps Tracker")
                .font(.title)
            Text("Steps Today: \(steps, specifier: "%.0f")")
                .font(.title2)
                .foregroundColor(.blue)
            Button("Refresh Steps") {
                requestHealthKitPermission()
            }
            .padding()
            .background(Color.green)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .padding()
    }
    func requestHealthKitPermission() {
        let types = Set([HKObjectType.quantityType(forIdentifier: .stepCount)!])
        healthStore.requestAuthorization(toShare: nil, read: types) { success, error in
            if success {
                fetchSteps()
            } else {
                print("HealthKit permission denied")
            }
        }
    }
    
    func fetchSteps() {
        let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
        let predicate = HKQuery.predicateForSamples(withStart: Calendar.current.startOfDay(for: Date()), end: Date())
        let query = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
            DispatchQueue.main.async {
                self.steps = result?.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0
            }
        }
        healthStore.execute(query)
    }
    
    struct ContentView_Previews: PreviewProvider {
        static var previews: some View {
            ContentView()
        }
    }
}
