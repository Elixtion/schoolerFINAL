import SwiftUI

struct ProfileView: View {
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = false
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                topBar
                
                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "#004b87"))
                            .frame(width: 100, height: 100)

                        Text("A")
                            .font(.system(size: 50, weight: .bold))
                            .foregroundColor(.white)
                    }

                    Text("Aarav Varghese")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Stanton College Preparatory High School")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    Text("Grade 11")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    Text("s12345678")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    Link(destination: URL(string: "https://www.youtube.com/watch?v=dQw4w9WgXcQ")!) {
                        Text("Privacy Policy")
                            .font(.title2)
                            .fontWeight(.bold)
                            .frame(width: 300, height: 75)
                            .background(Color(hex: "#004b87"))
                            .foregroundColor(.white)
                            .cornerRadius(8)
                            .padding(.top, 20)
                    }
                    
                    Link(destination: URL(string: "https://www.youtube.com/watch?v=dQw4w9WgXcQ")!) {
                        Text("Terms of Service")
                            .font(.title2)
                            .fontWeight(.bold)
                            .frame(width: 300, height: 75)
                            .background(Color(hex: "#004b87"))
                            .foregroundColor(.white)
                            .cornerRadius(8)
                            .padding(.top, 20)
                    }
                    
                    Button(action: {
                        isLoggedIn = false
                    }) {
                        Text("Log Out")
                            .font(.title2)
                            .fontWeight(.bold)
                            .frame(width: 300, height: 75)
                            .background(Color(hex: "#004b87"))
                            .foregroundColor(.white)
                            .cornerRadius(8)
                            .padding(.top, 20)
                    }
                
                }
                .padding(.top, 40)
                .frame(maxWidth: .infinity)

                Spacer()
            }
            .edgesIgnoringSafeArea(.top)
            .navigationBarHidden(true)
        }
    }

    private var topBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color(hex: "#004b87"))
                .frame(height: 62)
                .ignoresSafeArea(edges: .top)

            HStack {
                Text("Profile")
                    .font(.title)
                    .bold()
                    .foregroundColor(.white)
                    .padding(.horizontal)

                Spacer()
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
            .background(Color(hex: "#004b87"))
        }
    }
}

// Preview
struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
    }
}

