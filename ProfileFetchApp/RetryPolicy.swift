//
//  RetryPolicy.swift
//  ProfileFetchApp
//
//  Created by Love Pinnock on 1/14/26.
//
// Explicit retry policy for our requests using exponential backoff plus jitter
// Jitter will be a random Int
// Exponential rate will be 1.5
// There are recoverable errors (server side) -> Retry
// There are non-recoverable errors (decoding, invalid URL) -> No retry
// We will retry in NetworkClient service
// Max retries = 3
// Display on UI

//ChatGPT mental model
/*
 - What does a Reliability Layer accomplish
 1) When do we retry? We try on recoverable errors which are ONLY transient errors
 2) How long do we wait between retries? Base * 2^exp + Jitter for exponential backoff
 3) When do we stop retrying? On non-recoverable/transient errors or max retries reached
 4) How to expose this cleanly to callers? Additive evolution
 */

import Foundation

struct RetryPolicy {
    let maxRetries: Int //Maximum number of times we will retry
    let baseDelay: TimeInterval //Where we start
    let maxDelay: TimeInterval //Cap it for user experience
    let jitter: ClosedRange<Double>
    
    static let `default`: RetryPolicy = RetryPolicy(maxRetries: 3, baseDelay: 1, maxDelay: TimeInterval(4.0), jitter: 0.8...1.2)
    
    func delay (forAttempt attempt: Int) -> TimeInterval {
        let exp = baseDelay * pow(2.0, Double(attempt - 1))
        let cap = min(exp, maxDelay)
        let jitterAmount = Double.random(in: jitter)
        return cap * jitterAmount
    }
}
