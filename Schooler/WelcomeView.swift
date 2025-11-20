/*import SwiftUI

struct WelcomeView: View {
    @AppStorage("hasLaunchedBefore") private var hasLaunchedBefore = false
    @State private var navigateToLogin = false

    var body: some View {
        NavigationStack {
            VStack {
                
                Image(decorative: "Schooler")
                    .resizable()
                    .frame(width: 360, height: 345)
                
                Spacer()
                
                Text("Your Grades,\nOrganized.\n\nYour Future,\nSimplified.")
                    .font(.largeTitle)
                    .foregroundColor(.white)
                    .bold()

                Spacer()
                
                Button(action: {
                    hasLaunchedBefore = true
                    navigateToLogin = true
                }) {
                    Text("Get Started")
                        .foregroundColor(Color(#colorLiteral(red: 0, green: 0, blue: 0, alpha: 1))) // #004b87
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(10)
                        .padding(.horizontal, 40)
                        .font(.system(size: 20))
                }
                .padding(.bottom, 50)
            }
            .background(Color(#colorLiteral(red: 0, green: 0.294, blue: 0.529, alpha: 1)))
            .ignoresSafeArea()
            .navigationDestination(isPresented: $navigateToLogin) {
                ContentView()
            }
        }
    }
}


*/

import SwiftUI

let backgroundGradient = Color(hex: "007ddc")
struct WelcomeView: View {
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = false
    @State private var showLogin: Bool = false

    var body: some View {
        ZStack {
            backgroundGradient
                .ignoresSafeArea()
            if showLogin {
                ContentView()
                    .transition(.opacity)
            } else {
                VStack () {
                    
                    HStack() {
                
                        Spacer().frame(width: 10)
                        
                        Image(decorative: "SchoolerLogoDark")
                            .resizable()
                            .frame(width: 150, height: 150)
                        
                        
                        
                        VStack (){
                            
                            Spacer().frame(height: -50)
                            Text("Schooler")
                                .font(.system(size: 50))
                                .bold()
                        }
                        
                        Spacer()
                        
                    }
                    
                    
                    Spacer().frame(height: 75)
                    
                    Text("Vizualizing and planning grades made easy.")
                        .font(.system(size: 30))
                        .bold()
                    
                    Spacer().frame(height: 75)

                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showLogin = true
                        }
                    }){
                        Text("Get Started")
                            .foregroundColor(.black)
                            .bold()
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color(hex: "#FFFFFF"))
                            .cornerRadius(8)
                            .padding(.horizontal)
                            .font(.system(size: 20))
                    }
                    .padding(.bottom)
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: showLogin)
    }
}

#Preview {
    WelcomeView()
}
