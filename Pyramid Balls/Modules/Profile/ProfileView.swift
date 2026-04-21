import SwiftUI
import SwiftData
import PhotosUI

struct ProfileView: View {
    @Environment(\.modelContext) private var context
    
    // Получаем все нужные модели из SwiftData
    @Query private var users: [UserModel]
    @Query private var pyramids: [PyramidModel]
    @Query private var questions: [QuestionModel]
    
    // Состояния для фото и имени
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var isEditingName: Bool = false
    @State private var tempName: String = ""
    @FocusState private var isNameFocused: Bool
    
    // Удобный доступ к текущему юзеру
    private var currentUser: UserModel? {
        users.first
    }
    
    var body: some View {
        VStack {
            VStack(spacing: 24) {
                headerView
                ScrollView(showsIndicators: false) {
                    profileCardView
                    
                    statsCardsView
                    
                    dataManagementView
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }
        .bg() // Твой кастомный модификатор фона
        .hideKeyboardOnTap() // Твой модификатор скрытия клавиатуры
        .onAppear {
            setupUser()
        }
        // Обработка выбора нового фото
        .onChange(of: selectedPhotoItem) { oldValue, newValue in
            Task {
                if let data = try? await newValue?.loadTransferable(type: Data.self) {
                    currentUser?.photo = data
                }
            }
        }
    }
    
    // MARK: - Subviews
    
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                // Иконка шарика (заглушка)
                Circle()
                    .fill(
                        RadialGradient(gradient: Gradient(colors: [.pink, .purple]), center: .topLeading, startRadius: 5, endRadius: 20)
                    )
                    .frame(width: 24, height: 24)
                
                Text("PROFILE")
                    .font(.title)
                    .fontWeight(.black)
                    .italic()
                    .foregroundColor(.yellow)
                
                Spacer()
            }
            
            Text("Your personal space")
                .font(.body)
                .foregroundColor(.white.opacity(0.7))
        }
    }
    
    private var profileCardView: some View {
        VStack(spacing: 16) {
            // Аватар
            ZStack(alignment: .topTrailing) {
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    ZStack {
                        Circle()
                            .fill(Color.black.opacity(0.3))
                            .frame(width: 100, height: 100)
                            .overlay(
                                Circle().stroke(Color.yellow, lineWidth: 6)
                            )
                        
                        if let photoData = currentUser?.photo, let uiImage = UIImage(data: photoData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .clipShape(Circle())
                        } else {
                            // Дефолтный аватар (розовый шарик)
                            Circle()
                                .fill(
                                    RadialGradient(gradient: Gradient(colors: [.pink, .purple]), center: .top, startRadius: 10, endRadius: 50)
                                )
                                .frame(width: 88, height: 88)
                        }
                    }
                }
                
                // Кнопка удаления фото
                if currentUser?.photo != nil {
                    Button {
                        currentUser?.photo = nil
                        selectedPhotoItem = nil
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.pink)
                            .padding(6)
                            .background(Color.black)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.pink, lineWidth: 1))
                    }
                    .offset(x: 0, y: 0)
                }
            }
            
            // Имя пользователя
            HStack(spacing: 8) {
                if isEditingName {
                    TextField("Enter name", text: $tempName)
                        .focused($isNameFocused)
                        .font(.title2.bold())
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .onSubmit {
                            saveName()
                        }
                    
                    Button(action: saveName) {
                        Image(systemName: "checkmark")
                            .foregroundColor(.green)
                    }
                } else {
                    Text(currentUser?.name ?? "User")
                        .font(.title2)
                        .bold()
                        .foregroundColor(.white)
                    
                    Button {
                        tempName = currentUser?.name ?? "User"
                        isEditingName = true
                        isNameFocused = true
                    } label: {
                        Image(systemName: "pencil")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
            
            Text("Member since Apr 2026")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.5))
        }
        .padding(.vertical, 30)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.03))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
    
    private var statsCardsView: some View {
        HStack(spacing: 16) {
            statBox(
                value: pyramids.count,
                title: "TOTAL\nREFLECTIONS",
                color: Color(red: 0.5, green: 0.4, blue: 1.0) // Фиолетово-синий
            )
            
            statBox(
                value: questions.count,
                title: "QUESTIONS\nASKED",
                color: Color(red: 0.1, green: 0.8, blue: 0.5) // Зеленый
            )
        }
    }
    
    private func statBox(value: Int, title: String, color: Color) -> some View {
        VStack(spacing: 12) {
            Text("\(value)")
                .font(.system(size: 36, weight: .bold))
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Color.white.opacity(0.03))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
    
    private var dataManagementView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Data Management")
                .font(.headline)
                .foregroundColor(.white)
            
            Button(action: clearArchive) {
                HStack {
                    Image(systemName: "trash")
                    Text("Clear Archive")
                        .fontWeight(.semibold)
                }
                .foregroundColor(Color(red: 0.9, green: 0.2, blue: 0.4))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color(red: 0.9, green: 0.2, blue: 0.4).opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(red: 0.9, green: 0.2, blue: 0.4).opacity(0.3), lineWidth: 1))
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.03))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
    
    // MARK: - Logic Methods
    
    private func setupUser() {
        if users.isEmpty {
            let newUser = UserModel(name: "User")
            context.insert(newUser)
        }
    }
    
    private func saveName() {
        if !tempName.isEmpty {
            currentUser?.name = tempName
        }
        isEditingName = false
        isNameFocused = false
    }
    
    private func clearArchive() {
        // Удаляем все элементы PyramidModel
        for pyramid in pyramids {
            context.delete(pyramid)
        }
        
        // Удаляем все элементы QuestionModel
        for question in questions {
            context.delete(question)
        }
        
        // Принудительно сохраняем контекст (опционально, но рекомендуется при массовом удалении)
        try? context.save()
    }
}
