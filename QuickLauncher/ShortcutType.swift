//
//  ShortcutType.swift
//  QuickLauncher
//
//  Created by wangxin on 2025/11/16.
//


import Foundation
import SwiftUI
import Combine

enum ShortcutType: String, CaseIterable, Codable, Identifiable {
    case app
    case file
    case folder
    case url

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .app: return "应用 / 文件"
        case .file: return "文件"
        case .folder: return "文件夹"
        case .url: return "URL"
        }
    }
}

struct ShortcutMapping: Identifiable, Codable {
    let id: UUID
    var keyword: String
    var targetPath: String
    var type: ShortcutType
    var iconPath: String?

    init(id: UUID = UUID(),
         keyword: String,
         targetPath: String,
         type: ShortcutType = .app,
         iconPath: String? = nil) {
        self.id = id
        self.keyword = keyword
        self.targetPath = targetPath
        self.type = type
        self.iconPath = iconPath
    }
}

final class ShortcutStore: ObservableObject {
    @Published var mappings: [ShortcutMapping] = []
    
    private let saveURL: URL
    
    init() {
        let fm = FileManager.default
        let appSupport = try! fm.url(for: .applicationSupportDirectory,
                                     in: .userDomainMask,
                                     appropriateFor: nil,
                                     create: true)
        let dir = appSupport.appendingPathComponent("QuickLauncher", isDirectory: true)
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        self.saveURL = dir.appendingPathComponent("shortcuts.json")
        
        load()
    }
    
    func load() {
        guard FileManager.default.fileExists(atPath: saveURL.path) else { return }
        do {
            let data = try Data(contentsOf: saveURL)
            let decoded = try JSONDecoder().decode([ShortcutMapping].self, from: data)
            self.mappings = decoded
        } catch {
            print("load error:", error)
        }
    }
    
    func save() {
        do {
            let data = try JSONEncoder().encode(mappings)
            try data.write(to: saveURL)
        } catch {
            print("save error:", error)
        }
    }
    
    func add(_ mapping: ShortcutMapping) {
        mappings.append(mapping)
        save()
    }
    
    func remove(at offsets: IndexSet) {
        mappings.remove(atOffsets: offsets)
        save()
    }
    
    func update(_ mapping: ShortcutMapping) {
        if let index = mappings.firstIndex(where: { $0.id == mapping.id }) {
            mappings[index] = mapping
            save()
        }
    }

}
