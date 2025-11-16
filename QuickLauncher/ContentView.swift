//
//  ContentView.swift
//  QuickLauncher
//
//  Created by wangxin on 2025/11/16.
//
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: ShortcutStore

    // ✅ 不再用 showingEditor，改用 editingMapping 是否为 nil 控制 sheet
    @State private var editingMapping: ShortcutMapping?
    @State private var isNew = true

    // 提示信息
    @State private var message: String = ""

    // 查询条件
    @State private var keywordFilter: String = ""     // 关键词模糊
    @State private var fileNameFilter: String = ""    // 原文件名模糊
    @State private var typeFilter: ShortcutType? = nil

    // 分页
    @State private var pageSize: Int = 10
    @State private var currentPage: Int = 1

    // MARK: - 过滤 + 分页

    private var filteredMappings: [ShortcutMapping] {
        store.mappings.filter { m in
            let kwOK: Bool = {
                let kw = keywordFilter.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !kw.isEmpty else { return true }
                return m.keyword.localizedCaseInsensitiveContains(kw)
            }()

            let fileName = URL(fileURLWithPath: m.targetPath).lastPathComponent
            let fnOK: Bool = {
                let fn = fileNameFilter.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !fn.isEmpty else { return true }
                return fileName.localizedCaseInsensitiveContains(fn)
            }()

            let typeOK: Bool = {
                guard let t = typeFilter else { return true }
                return m.type == t
            }()

            return kwOK && fnOK && typeOK
        }
    }

    private var totalPages: Int {
        let count = filteredMappings.count
        guard count > 0 else { return 1 }
        return max(1, Int(ceil(Double(count) / Double(pageSize))))
    }

    private var pagedMappings: [ShortcutMapping] {
        let count = filteredMappings.count
        guard count > 0 else { return [] }

        let safePage = min(max(1, currentPage), totalPages)
        let start = (safePage - 1) * pageSize
        let end = min(start + pageSize, count)
        if start >= end { return [] }
        return Array(filteredMappings[start..<end])
    }

    // MARK: - View

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            headerBar
            filtersBar

            if !message.isEmpty {
                Text(message)
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
            }

            List {
                ForEach(pagedMappings) { m in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(m.keyword)
                                .font(.headline)

                            Text(m.targetPath)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Button("编辑") {
                            startEdit(mapping: m)
                        }
                        .buttonStyle(BorderlessButtonStyle())

                        Button {
                            deleteMapping(m)
                        } label: {
                            Image(systemName: "trash")
                        }
                        .buttonStyle(BorderlessButtonStyle())
                        .foregroundColor(.red)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        startEdit(mapping: m)
                    }
                    .padding(.vertical, 4)
                }
            }

            paginationBar
        }
        // ✅ 关键：用 item 版本的 sheet，editingMapping 有值时展示
        .sheet(item: $editingMapping) { mapping in
            ShortcutEditorView(
                draft: mapping,
                isNew: isNew,
                onSave: { updated in
                    saveMapping(updated)
                }
            )
        }
        .frame(minWidth: 800, minHeight: 480)
        .onChange(of: keywordFilter) { _ in currentPage = 1 }
        .onChange(of: fileNameFilter) { _ in currentPage = 1 }
        .onChange(of: typeFilter) { _ in currentPage = 1 }
        .onChange(of: pageSize) { _ in currentPage = 1 }
    }

    private var headerBar: some View {
        HStack {
            Text("快捷启动映射")
                .font(.title2)
                .bold()
                .padding(.leading)

            Spacer()

            Button {
                startAdd()
            } label: {
                Label("新增", systemImage: "plus")
            }
            .keyboardShortcut("n", modifiers: [.command])
            .padding(.trailing)
        }
        .padding(.vertical, 8)
    }

    private var filtersBar: some View {
        HStack(spacing: 12) {
            HStack {
                Text("关键词：")
                TextField("按关键字模糊查询", text: $keywordFilter)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .frame(width: 180)
            }

            HStack {
                Text("文件名：")
                TextField("按原文件名模糊查询", text: $fileNameFilter)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .frame(width: 200)
            }

            HStack {
                Text("类型：")

                Menu {
                    Button("全部类型") {
                        typeFilter = nil
                    }
                    Divider()
                    ForEach(ShortcutType.allCases) { t in
                        Button(t.displayName) {
                            typeFilter = t
                        }
                    }
                } label: {
                    HStack {
                        Text(typeFilterTitle)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.secondary.opacity(0.4), lineWidth: 1)
                    )
                }
                .frame(width: 200)
            }

            Spacer()
        }
        .padding(.horizontal)
    }


    private var paginationBar: some View {
        HStack {
            HStack(spacing: 8) {
                Text("每页：")
                Picker("", selection: $pageSize) {
                    Text("10").tag(10)
                    Text("20").tag(20)
                    Text("50").tag(50)
                }
                .frame(width: 80)
            }

            Spacer()

            Text("共 \(filteredMappings.count) 条，\(totalPages) 页")
                .font(.footnote)
                .foregroundColor(.secondary)

            Button("上一页") {
                currentPage = max(1, currentPage - 1)
            }
            .disabled(currentPage <= 1)

            Text("第 \(min(currentPage, totalPages))/\(totalPages) 页")
                .frame(width: 110, alignment: .center)

            Button("下一页") {
                currentPage = min(totalPages, currentPage + 1)
            }
            .disabled(currentPage >= totalPages)
                .padding(.trailing)
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
    }

    // MARK: - Actions

    private func startAdd() {
        let newMapping = ShortcutMapping(
            keyword: "",
            targetPath: "",
            type: .app,
            iconPath: nil
        )
        isNew = true
        editingMapping = newMapping   // ✅ 只改这个，让 sheet 弹出来
    }

    private func startEdit(mapping: ShortcutMapping) {
        isNew = false
        editingMapping = mapping      // ✅ 同理
    }

    private func saveMapping(_ mapping: ShortcutMapping) {
        do {
            try AppBundleGenerator.generate(for: mapping)
            if isNew {
                store.add(mapping)
            } else {
                store.update(mapping)
            }
            message = "已\(isNew ? "新增" : "更新")映射：\(mapping.keyword)"
        } catch {
            message = "生成启动器失败：\(error.localizedDescription)"
        }
        // 这里不用手动 dismiss，ShortcutEditorView 内部点“取消/保存”会调 dismiss()
        // sheet dismiss 后，SwiftUI 会自动把 editingMapping 置回 nil
    }

    private func deleteMapping(_ mapping: ShortcutMapping) {
        guard let index = store.mappings.firstIndex(where: { $0.id == mapping.id }) else { return }

        let fm = FileManager.default
        let safeName = mapping.keyword
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "_")

        let home = FileManager.default.homeDirectoryForCurrentUser
        let baseDir = home.appendingPathComponent("Applications/QuickLaunchers", isDirectory: true)
        let appURL = baseDir.appendingPathComponent("\(safeName).app", isDirectory: true)

        if fm.fileExists(atPath: appURL.path) {
            try? fm.removeItem(at: appURL)
        }

        store.remove(at: IndexSet(integer: index))
        message = "已删除映射：\(mapping.keyword)"
    }
    
    private var typeFilterTitle: String {
        if let t = typeFilter {
            return t.displayName
        } else {
            return "全部类型"
        }
    }

}
