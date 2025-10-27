//
//  Untitled.swift
//  ToDo
//
//  Created by Данила Спиридонов on 26.10.2025.
//

import SwiftUI
import CoreData

struct TodosListView: View {
    @StateObject var presenter: TodosListPresenter
    @EnvironmentObject private var appRouter: AppRouter
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack {
            List {
                ForEach(presenter.items, id: \Todo._objectID) { todo in
                    HStack(alignment: .top) {
                        Button(action: { presenter.toggleCompleted(todo) }) {
                            Image(todo.completed ? "iconeTrue" : "iconeFalse")
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            let title = normalized(todo.title)
                            if !title.isEmpty {
                                Text(title)
                                    .font(.headline)
                                    .strikethrough(todo.completed, color: .gray)
                            }
                            
                            let desc = normalized(todo.desc)
                            if !desc.isEmpty {
                                Text(desc)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            
                            if let date = todo.createdAt {
                                Text(Self.dateFormatter.string(from: date))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                    }
                    .contentShape(Rectangle())
                    .contextMenu(menuItems: {
                        Button {
                            presenter.editTapped(todo)
                        } label: {
                            Label {
                                Text("Редактировать")
                            } icon: {
                                Image("edit")
                                    .renderingMode(.template)
                                    .foregroundStyle(colorScheme == .dark ? .white : .primary)
                            }
                        }
                        ShareLink(item: shareText(for: todo)) {
                            Label {
                                Text("Поделиться")
                            } icon: {
                                Image("export")
                                    .renderingMode(.template)
                                    .foregroundStyle(colorScheme == .dark ? .white : .primary)
                            }
                        }
                        Button(role: .destructive) {
                            presenter.delete(todo)
                        } label: {
                            Label {
                                Text("Удалить")
                            } icon: {
                                Image("trash")
                                    .renderingMode(.template)
                                    .foregroundStyle(colorScheme == .dark ? .white : .primary)
                            }
                        }
                    }, preview: {
                        previewCard(for: todo)
                    })
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            presenter.delete(todo)
                        } label: {
                            Image(systemName: "trash")
                        }
                    }
                }
            }
            .listStyle(.plain)
        }
        .navigationTitle("Задачи")
        .searchable(
            text: Binding(
                get: { presenter.isLoading ? "" : presenter.searchText },
                set: { presenter.setSearch($0) }
            ),
            placement: .navigationBarDrawer(displayMode: .always)
        )
        .disabled(presenter.isLoading)
        .opacity(presenter.isLoading ? 0 : 1)
        .onAppear {
            presenter.onAppear()
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSManagedObjectContextDidSave)) { _ in
            presenter.refresh()
        }
        .safeAreaInset(edge: .bottom) {
            HStack {
                Spacer()
                Text(tasksCountTitle(presenter.items.count))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Button(action: { presenter.addTapped() }) {
                    Image(systemName: "square.and.pencil")
                        .font(.system(size: 18, weight: .semibold))
                        .padding(10)
                        .foregroundStyle(.yellow)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 8)
            .background(.bar)
        }
        .overlay {
            if presenter.isLoading {
                ZStack {
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .ignoresSafeArea()
                    VStack(spacing: 12) {
                        ProgressView("Загрузка...")
                            .progressViewStyle(.circular)
                            .tint(.yellow)
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(.thinMaterial)
                    )
                    .padding()
                }
                .allowsHitTesting(true)
            }
        }
    }

    private func previewCard(for todo: Todo) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            let title = normalized(todo.title)
            if !title.isEmpty {
                Text(title)
                    .font(.title3.weight(.semibold))
            }
            let desc = normalized(todo.desc)
            if !desc.isEmpty {
                Text(desc)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if let date = todo.createdAt {
                Text(Self.dateFormatter.string(from: date))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.regularMaterial)
        )
        .padding(.horizontal, 8)
    }

    private func shareText(for todo: Todo) -> String {
        var parts: [String] = []
        let title = normalized(todo.title)
        if !title.isEmpty { parts.append(title) }
        let desc = normalized(todo.desc)
        if !desc.isEmpty { parts.append(desc) }
        if let date = todo.createdAt {
            parts.append(Self.dateFormatter.string(from: date))
        }
        return parts.joined(separator: "\n")
    }

    private func normalized(_ s: String?) -> String {
        let raw = (s ?? "")
        let lines = raw
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        return lines.joined(separator: "\n")
    }

    private func tasksCountTitle(_ n: Int) -> String {
        let mod10 = n % 10
        let mod100 = n % 100
        let word: String
        if mod10 == 1 && mod100 != 11 {
            word = "Задача"
        } else if (2...4).contains(mod10) && !(12...14).contains(mod100) {
            word = "Задачи"
        } else {
            word = "Задач"
        }
        return "\(n) \(word)"
    }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "dd/MM/yy"
        return f
    }()
}

extension Todo { var _objectID: NSManagedObjectID { objectID } }
