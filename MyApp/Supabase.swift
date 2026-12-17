//
//  Supabase.swift
//  MyApp
//
//  Created by Matt Lau on 12/16/26.
//

import Foundation
import Supabase

let supabase = SupabaseClient(
    supabaseURL: URL(string: "https://mfvomicmtvrvzgvysthx.supabase.co")!,
    supabaseKey: "sb_publishable_kjHb_yuhKpCI7NLCzVpydg_ehSZDSeC",
    options: SupabaseClientOptions(auth: .init(emitLocalSessionAsInitialSession: true))
)
