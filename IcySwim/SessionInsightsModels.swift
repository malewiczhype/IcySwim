//
//  SessionInsightsModels.swift
//  IcySwim
//
//  Models for session insights and recommendations
//

import Foundation

//
//  SessionInsightsModels.swift
//  IcySwim
//
//  Models for session insights and recommendations
//

import Foundation

// MARK: - Enhanced Session Insights Models (v1.1.0)

struct SessionInsights: Codable {
    let schemaVersion: String
    let created: String
    let description: String
    let variablesDoc: [String]
    let userVariables: UserVariableDefinitions
    let sessionFlags: SessionFlags
    let outputs: OutputDefinitions
    let globalAdjustments: GlobalAdjustments
    let temperatureProfiles: [TemperatureProfile]
    let riskScoreComputation: RiskScoreComputation
    let examples: [SessionExample]
    
    enum CodingKeys: String, CodingKey {
        case schemaVersion = "schema_version"
        case created
        case description
        case variablesDoc = "variables_doc"
        case userVariables = "user_variables"
        case sessionFlags = "session_flags"
        case outputs
        case globalAdjustments = "global_adjustments"
        case temperatureProfiles = "temperature_profiles"
        case riskScoreComputation = "risk_score_computation"
        case examples
    }
}

struct UserVariableDefinitions: Codable {
    let required: [String]
    let optional: [String]
    let notes: [String]
}

struct SessionFlags: Codable {
    let tempC: Double?
    let durationMin: Double?
    let faceImmersion: Bool
    let breathHold: Bool
    let postExercise: Bool
    let habituatedExposureCount: Int
    
    enum CodingKeys: String, CodingKey {
        case tempC = "temp_c"
        case durationMin = "duration_min"
        case faceImmersion = "face_immersion"
        case breathHold = "breath_hold"
        case postExercise = "post_exercise"
        case habituatedExposureCount = "habituated_exposure_count"
    }
}

struct OutputDefinitions: Codable {
    let riskScore: RiskScoreDefinition
    let adaptationTags: [String]
    let explanations: Bool
    
    enum CodingKeys: String, CodingKey {
        case riskScore = "risk_score"
        case adaptationTags = "adaptation_tags"
        case explanations
    }
}

struct RiskScoreDefinition: Codable {
    let scale: String
    let bands: [RiskBand]
}

struct RiskBand: Codable {
    let range: String
    let label: String
    let action: String
}

struct GlobalAdjustments: Codable {
    let notes: [String]
    let adjustments: [GlobalAdjustment]
}

struct GlobalAdjustment: Codable {
    let when: String
    let shift: [String: Int]?
    let target: String?
    let riskDelta: Int?
    let toleranceShiftBpm: Int?
    let note: String
    
    enum CodingKeys: String, CodingKey {
        case when
        case shift
        case target
        case riskDelta = "risk_delta"
        case toleranceShiftBpm = "tolerance_shift_bpm"
        case note
    }
}

struct TemperatureProfile: Codable {
    let tempRange: String
    let description: String
    let heartRateAnalysis: HeartRateAnalysis
    let recommendations: [TemperatureRecommendation]
    
    enum CodingKeys: String, CodingKey {
        case tempRange = "temp_range"
        case description
        case heartRateAnalysis = "heart_rate_analysis"
        case recommendations
    }
}

struct HeartRateAnalysis: Codable {
    let hrMax: HeartRateMetric
    let hrAvg: HeartRateMetric
    let hrMin: HeartRateMetric
    
    enum CodingKeys: String, CodingKey {
        case hrMax = "hr_max"
        case hrAvg = "hr_avg"
        case hrMin = "hr_min"
    }
}

struct HeartRateMetric: Codable {
    let base: MetricBase
    let comparativeRules: [ComparativeRule]
    let modifiers: [RuleModifier]
    
    enum CodingKeys: String, CodingKey {
        case base
        case comparativeRules = "comparative_rules"
        case modifiers
    }
}

struct MetricBase: Codable {
    let meaning: String
    let riskWeight: Double
    
    enum CodingKeys: String, CodingKey {
        case meaning
        case riskWeight = "risk_weight"
    }
}

struct ComparativeRule: Codable {
    let condition: String
    let interpretation: String
    let risk: Int
    let tags: [String]
}

struct RuleModifier: Codable {
    let when: String
    let riskDelta: Int?
    let toleranceShiftBpm: Int?
    let note: String?
    
    enum CodingKeys: String, CodingKey {
        case when
        case riskDelta = "risk_delta"
        case toleranceShiftBpm = "tolerance_shift_bpm"
        case note
    }
}

struct TemperatureRecommendation: Codable {
    let when: String
    let action: String
}

struct RiskScoreComputation: Codable {
    let method: String
    let steps: [String]
}

struct SessionExample: Codable {
    let name: String
    let user: ExampleUser
    let session: ExampleSession
    let expectedSummary: String
    
    enum CodingKeys: String, CodingKey {
        case name
        case user
        case session
        case expectedSummary = "expected_summary"
    }
}

struct ExampleUser: Codable {
    let rhr: Int
    let hrv: Double
    let vo2max: Double
    let age: Int
    let gender: String
}

struct ExampleSession: Codable {
    let tempC: Double
    let durationMin: Double
    let hrMax: Int
    let hrAvg: Int
    let hrMin: Int
    let faceImmersion: Bool
    let breathHold: Bool
    let postExercise: Bool
    let habituatedExposureCount: Int
    
    enum CodingKeys: String, CodingKey {
        case tempC = "temp_c"
        case durationMin = "duration_min"
        case hrMax = "hr_max"
        case hrAvg = "hr_avg"
        case hrMin = "hr_min"
        case faceImmersion = "face_immersion"
        case breathHold = "breath_hold"
        case postExercise = "post_exercise"
        case habituatedExposureCount = "habituated_exposure_count"
    }
}

// MARK: - Session Analysis Result

struct SessionAnalysis {
    let temperatureCategory: String
    let temperatureDescription: String
    let maxHRAnalysis: HRAnalysis
    let minHRAnalysis: HRAnalysis
    let avgHRAnalysis: HRAnalysis
    let userHealthContext: UserHealthContext?
}

struct HRAnalysis {
    let level: String
    let recommendation: String
    let value: Int
    let category: String // "Max", "Min", or "Avg"
    let personalizedInsight: String? // New personalized insight based on user's health data
}

struct UserHealthContext {
    let restingHeartRate: Int?
    let age: Int?
    let vo2Max: Double?
    let heartRateVariability: Double?
    let biologicalSex: String?
    
    // Calculated insights
    var heartRateReserve: Int? {
        guard let rhr = restingHeartRate, let age = age else { return nil }
        let maxHR = 220 - age
        return maxHR - rhr
    }
    
    var vo2MaxCategory: String? {
        guard let vo2 = vo2Max, let age = age, let sex = biologicalSex else { return nil }
        
        // VO2 Max categories by age and sex (American Heart Association guidelines)
        let isMale = sex.lowercased() == "male"
        
        switch age {
        case 20...29:
            if isMale {
                if vo2 >= 51 { return "Excellent" }
                else if vo2 >= 45 { return "Good" }
                else if vo2 >= 41 { return "Fair" }
                else { return "Needs Improvement" }
            } else {
                if vo2 >= 45 { return "Excellent" }
                else if vo2 >= 39 { return "Good" }
                else if vo2 >= 35 { return "Fair" }
                else { return "Needs Improvement" }
            }
        case 30...39:
            if isMale {
                if vo2 >= 49 { return "Excellent" }
                else if vo2 >= 43 { return "Good" }
                else if vo2 >= 39 { return "Fair" }
                else { return "Needs Improvement" }
            } else {
                if vo2 >= 43 { return "Excellent" }
                else if vo2 >= 37 { return "Good" }
                else if vo2 >= 33 { return "Fair" }
                else { return "Needs Improvement" }
            }
        case 40...49:
            if isMale {
                if vo2 >= 47 { return "Excellent" }
                else if vo2 >= 41 { return "Good" }
                else if vo2 >= 37 { return "Fair" }
                else { return "Needs Improvement" }
            } else {
                if vo2 >= 41 { return "Excellent" }
                else if vo2 >= 35 { return "Good" }
                else if vo2 >= 31 { return "Fair" }
                else { return "Needs Improvement" }
            }
        case 50...59:
            if isMale {
                if vo2 >= 45 { return "Excellent" }
                else if vo2 >= 39 { return "Good" }
                else if vo2 >= 35 { return "Fair" }
                else { return "Needs Improvement" }
            } else {
                if vo2 >= 39 { return "Excellent" }
                else if vo2 >= 33 { return "Good" }
                else if vo2 >= 29 { return "Fair" }
                else { return "Needs Improvement" }
            }
        default:
            if isMale {
                if vo2 >= 43 { return "Excellent" }
                else if vo2 >= 37 { return "Good" }
                else if vo2 >= 33 { return "Fair" }
                else { return "Needs Improvement" }
            } else {
                if vo2 >= 37 { return "Excellent" }
                else if vo2 >= 31 { return "Good" }
                else if vo2 >= 27 { return "Fair" }
                else { return "Needs Improvement" }
            }
        }
    }
    
    var hrvCategory: String? {
        guard let hrv = heartRateVariability, let age = age else { return nil }
        
        // HRV categories by age (approximate ranges in ms)
        switch age {
        case 20...29:
            if hrv >= 50 { return "Excellent" }
            else if hrv >= 35 { return "Good" }
            else if hrv >= 25 { return "Fair" }
            else { return "Needs Improvement" }
        case 30...39:
            if hrv >= 45 { return "Excellent" }
            else if hrv >= 30 { return "Good" }
            else if hrv >= 20 { return "Fair" }
            else { return "Needs Improvement" }
        case 40...49:
            if hrv >= 40 { return "Excellent" }
            else if hrv >= 25 { return "Good" }
            else if hrv >= 18 { return "Fair" }
            else { return "Needs Improvement" }
        default:
            if hrv >= 35 { return "Excellent" }
            else if hrv >= 20 { return "Good" }
            else if hrv >= 15 { return "Fair" }
            else { return "Needs Improvement" }
        }
    }
}

// MARK: - Enhanced Insights Manager

class SessionInsightsManager {
    static let shared = SessionInsightsManager()
    private var insights: SessionInsights?
    
    private init() {
        loadInsights()
    }
    
    private func loadInsights() {
        guard let url = Bundle.main.url(forResource: "SessionInsights", withExtension: "JSON") else {
            print("❌ Could not find SessionInsights.JSON in app bundle")
            return
        }
        
        guard let data = try? Data(contentsOf: url) else {
            print("❌ Could not read SessionInsights.JSON data")
            return
        }
        
        do {
            insights = try JSONDecoder().decode(SessionInsights.self, from: data)
            print("✅ Successfully loaded enhanced session insights v\(insights?.schemaVersion ?? "unknown")")
        } catch {
            print("❌ Error decoding SessionInsights.JSON: \(error)")
        }
    }
    
    func analyzeSession(_ session: ColdSession) -> SessionAnalysis? {
        guard let insights = insights else {
            print("⚠️ Session insights not loaded, attempting to reload...")
            loadInsights()
            return nil
        }
        
        guard let maxHR = session.heartRateMax,
              let minHR = session.heartRateMin,
              let avgHR = session.heartRateAvg else {
            print("⚠️ Missing heart rate data for session analysis")
            return nil
        }
        
        // Get user health context for personalized insights
        let healthContext = createUserHealthContext()
        
        // Find appropriate temperature profile
        guard let tempProfile = findTemperatureProfile(for: session.waterTemp, in: insights.temperatureProfiles) else {
            print("⚠️ Could not find temperature profile for \(session.waterTemp)°C")
            return nil
        }
        
        // Create evaluation context
        let evalContext = EvaluationContext(
            session: session,
            userContext: healthContext,
            tempProfile: tempProfile
        )
        
        // Evaluate each HR metric using comparative rules
        let maxAnalysis = evaluateHeartRateMetric(
            value: maxHR,
            metric: tempProfile.heartRateAnalysis.hrMax,
            category: "Max",
            context: evalContext
        )
        
        let minAnalysis = evaluateHeartRateMetric(
            value: minHR,
            metric: tempProfile.heartRateAnalysis.hrMin,
            category: "Min",
            context: evalContext
        )
        
        let avgAnalysis = evaluateHeartRateMetric(
            value: avgHR,
            metric: tempProfile.heartRateAnalysis.hrAvg,
            category: "Avg",
            context: evalContext
        )
        
        return SessionAnalysis(
            temperatureCategory: tempProfile.tempRange,
            temperatureDescription: tempProfile.description,
            maxHRAnalysis: maxAnalysis,
            minHRAnalysis: minAnalysis,
            avgHRAnalysis: avgAnalysis,
            userHealthContext: healthContext
        )
    }
    
    private func createUserHealthContext() -> UserHealthContext? {
        let healthMetrics = HealthDataManager.shared.healthMetrics
        
        // Only create context if we have some meaningful data
        guard healthMetrics.hasAnyData else { return nil }
        
        return UserHealthContext(
            restingHeartRate: healthMetrics.restingHeartRate,
            age: healthMetrics.age,
            vo2Max: healthMetrics.vo2Max,
            heartRateVariability: healthMetrics.heartRateVariability,
            biologicalSex: healthMetrics.sexString
        )
    }
    
    private func findTemperatureProfile(for temp: Double, in profiles: [TemperatureProfile]) -> TemperatureProfile? {
        for profile in profiles {
            if isTemperatureInRange(temp, range: profile.tempRange) {
                return profile
            }
        }
        return nil
    }
    
    private func isTemperatureInRange(_ temp: Double, range: String) -> Bool {
        // Parse range like "0-5C", "5-10C", "10-15C"
        let cleanRange = range.replacingOccurrences(of: "C", with: "")
        let components = cleanRange.split(separator: "-")
        
        guard components.count == 2,
              let minTemp = Double(components[0]),
              let maxTemp = Double(components[1]) else {
            return false
        }
        
        return temp >= minTemp && temp <= maxTemp
    }
    
    private func evaluateHeartRateMetric(
        value: Int,
        metric: HeartRateMetric,
        category: String,
        context: EvaluationContext
    ) -> HRAnalysis {
        
        var riskScore = 0
        var level = "Unknown"
        var recommendation = "No specific recommendation available."
        var tags: [String] = []
        var personalizedInsight: String?
        
        // Evaluate comparative rules
        for rule in metric.comparativeRules {
            if evaluateCondition(rule.condition, hrValue: value, context: context) {
                riskScore = rule.risk
                level = determineLevelFromTags(rule.tags)
                recommendation = rule.interpretation
                tags = rule.tags
                break
            }
        }
        
        // Apply modifiers
        for modifier in metric.modifiers {
            if evaluateCondition(modifier.when, hrValue: value, context: context) {
                if let delta = modifier.riskDelta {
                    riskScore += delta
                }
                // Add modifier note to personalized insight
                if let note = modifier.note {
                    if personalizedInsight == nil {
                        personalizedInsight = note
                    } else {
                        personalizedInsight! += " " + note
                    }
                }
            }
        }
        
        // Clamp risk score
        riskScore = max(0, min(100, riskScore))
        
        return HRAnalysis(
            level: level,
            recommendation: recommendation,
            value: value,
            category: category,
            personalizedInsight: personalizedInsight
        )
    }
    
    private func evaluateCondition(_ condition: String, hrValue: Int, context: EvaluationContext) -> Bool {
        guard let userContext = context.userContext else { 
            print("⚠️ No user context available for condition evaluation")
            return false 
        }
        
        let rhr = userContext.restingHeartRate ?? 60
        let age = userContext.age ?? 30
        let vo2max = userContext.vo2Max ?? 40
        let hrv = userContext.heartRateVariability ?? 30
        let gender = userContext.biologicalSex?.lowercased() ?? "unknown"
        
        // For heart rate conditions, replace hr_max, hr_avg, hr_min with the actual value being evaluated
        var evaluationString = condition
            .replacingOccurrences(of: "hr_max", with: "\(hrValue)")
            .replacingOccurrences(of: "hr_avg", with: "\(hrValue)")
            .replacingOccurrences(of: "hr_min", with: "\(hrValue)")
            .replacingOccurrences(of: "rhr", with: "\(rhr)")
            .replacingOccurrences(of: "age", with: "\(age)")
            .replacingOccurrences(of: "vo2max", with: "\(vo2max)")
            .replacingOccurrences(of: "hrv", with: "\(hrv)")
        
        print("🔍 Evaluating condition: '\(condition)' -> '\(evaluationString)' with hrValue: \(hrValue)")
        
        // Handle gender comparisons
        if evaluationString.contains("gender") {
            if evaluationString.contains("gender == 'male'") {
                let genderMatch = gender == "male"
                evaluationString = evaluationString.replacingOccurrences(of: "gender == 'male'", with: genderMatch ? "true" : "false")
            } else if evaluationString.contains("gender == 'female'") {
                let genderMatch = gender == "female"
                evaluationString = evaluationString.replacingOccurrences(of: "gender == 'female'", with: genderMatch ? "true" : "false")
            } else if evaluationString.contains("gender == 'other'") {
                let genderMatch = gender == "other"
                evaluationString = evaluationString.replacingOccurrences(of: "gender == 'other'", with: genderMatch ? "true" : "false")
            }
        }
        
        // Evaluate complex conditions with && operators
        if evaluationString.contains("&&") {
            let components = evaluationString.components(separatedBy: "&&")
            let results = components.map { component in
                evaluateSimpleCondition(component.trimmingCharacters(in: .whitespaces), userValues: (rhr: rhr, age: age, vo2max: vo2max, hrv: hrv, gender: gender))
            }
            let result = results.allSatisfy { $0 }
            print("✅ Complex condition result: \(result)")
            return result
        }
        
        // Evaluate simple condition
        let result = evaluateSimpleCondition(evaluationString, userValues: (rhr: rhr, age: age, vo2max: vo2max, hrv: hrv, gender: gender))
        print("✅ Simple condition result: \(result)")
        return result
    }
    
    private func determineLevelFromTags(_ tags: [String]) -> String {
        // Prioritize tags in order of specificity
        let priorityOrder = ["Dangerous", "Poor", "OK", "Good", "Advanced", "Elite", "Super Elite"]
        
        for priority in priorityOrder {
            if tags.contains(priority) {
                return priority
            }
        }
        
        return tags.first ?? "Unknown"
    }
    
    private func evaluateSimpleCondition(_ condition: String, userValues: (rhr: Int, age: Int, vo2max: Double, hrv: Double, gender: String)) -> Bool {
        let trimmedCondition = condition.trimmingCharacters(in: .whitespaces)
        
        // Handle parentheses by evaluating expressions inside them first
        if trimmedCondition.contains("(") && trimmedCondition.contains(")") {
            var workingCondition = trimmedCondition
            
            // Find and evaluate parenthetical expressions
            let regex = try! NSRegularExpression(pattern: "\\(([^()]+)\\)", options: [])
            let matches = regex.matches(in: workingCondition, options: [], range: NSRange(location: 0, length: workingCondition.count))
            
            for match in matches.reversed() {
                let range = match.range(at: 1)
                let startIndex = workingCondition.index(workingCondition.startIndex, offsetBy: range.location)
                let endIndex = workingCondition.index(startIndex, offsetBy: range.length)
                let expression = String(workingCondition[startIndex..<endIndex])
                
                // Evaluate the expression inside parentheses
                let result = evaluateArithmeticExpression(expression)
                
                // Replace the entire parenthetical expression with the result
                let fullRange = match.range
                let fullStartIndex = workingCondition.index(workingCondition.startIndex, offsetBy: fullRange.location)
                let fullEndIndex = workingCondition.index(fullStartIndex, offsetBy: fullRange.length)
                workingCondition.replaceSubrange(fullStartIndex..<fullEndIndex, with: "\(result)")
            }
            
            return evaluateSimpleCondition(workingCondition, userValues: userValues)
        }
        
        // Handle comparison operators
        if trimmedCondition.contains(">=") {
            let components = trimmedCondition.components(separatedBy: ">=")
            if components.count == 2,
               let left = Double(components[0].trimmingCharacters(in: .whitespaces)),
               let right = Double(components[1].trimmingCharacters(in: .whitespaces)) {
                return left >= right
            }
        }
        
        if trimmedCondition.contains("<=") {
            let components = trimmedCondition.components(separatedBy: "<=")
            if components.count == 2,
               let left = Double(components[0].trimmingCharacters(in: .whitespaces)),
               let right = Double(components[1].trimmingCharacters(in: .whitespaces)) {
                return left <= right
            }
        }
        
        if trimmedCondition.contains(">") {
            let components = trimmedCondition.components(separatedBy: ">")
            if components.count == 2,
               let left = Double(components[0].trimmingCharacters(in: .whitespaces)),
               let right = Double(components[1].trimmingCharacters(in: .whitespaces)) {
                return left > right
            }
        }
        
        if trimmedCondition.contains("<") {
            let components = trimmedCondition.components(separatedBy: "<")
            if components.count == 2,
               let left = Double(components[0].trimmingCharacters(in: .whitespaces)),
               let right = Double(components[1].trimmingCharacters(in: .whitespaces)) {
                return left < right
            }
        }
        
        // Handle boolean values
        if trimmedCondition == "true" {
            return true
        }
        if trimmedCondition == "false" {
            return false
        }
        
        return false
    }
    
    private func evaluateArithmeticExpression(_ expression: String) -> Double {
        // Simple arithmetic evaluator for expressions like "rhr + 80"
        let trimmed = expression.trimmingCharacters(in: .whitespaces)
        
        if trimmed.contains("+") {
            let components = trimmed.components(separatedBy: "+")
            if components.count == 2,
               let left = Double(components[0].trimmingCharacters(in: .whitespaces)),
               let right = Double(components[1].trimmingCharacters(in: .whitespaces)) {
                return left + right
            }
        }
        
        if trimmed.contains("-") {
            let components = trimmed.components(separatedBy: "-")
            if components.count == 2,
               let left = Double(components[0].trimmingCharacters(in: .whitespaces)),
               let right = Double(components[1].trimmingCharacters(in: .whitespaces)) {
                return left - right
            }
        }
        
        if trimmed.contains("*") {
            let components = trimmed.components(separatedBy: "*")
            if components.count == 2,
               let left = Double(components[0].trimmingCharacters(in: .whitespaces)),
               let right = Double(components[1].trimmingCharacters(in: .whitespaces)) {
                return left * right
            }
        }
        
        if trimmed.contains("/") {
            let components = trimmed.components(separatedBy: "/")
            if components.count == 2,
               let left = Double(components[0].trimmingCharacters(in: .whitespaces)),
               let right = Double(components[1].trimmingCharacters(in: .whitespaces)) {
                return left / right
            }
        }
        
        // If no operators, try to parse as number
        return Double(trimmed) ?? 0
    }
}

// MARK: - Evaluation Context

struct EvaluationContext {
    let session: ColdSession
    let userContext: UserHealthContext?
    let tempProfile: TemperatureProfile
}