import SwiftUI

struct ImprovedConnectionPath: Shape {
    let from: CGPoint
    let to: CGPoint
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: from)
        
        let midY = (from.y + to.y) / 2
        
        path.addLine(to: CGPoint(x: from.x, y: midY))
        path.addLine(to: CGPoint(x: to.x, y: midY))
        path.addLine(to: to)
        
        return path
    }
}

struct ConnectionLinesView: View {
    let connections: [(from: CGPoint, to: CGPoint)]
    let scale: CGFloat
    let offset: CGSize
    
    var body: some View {
        ZStack {
            ForEach(connections.indices, id: \.self) { index in
                let connection = connections[index]
                
                ImprovedConnectionPath(
                    from: connection.from,
                    to: connection.to
                )
                .stroke(
                    LinearGradient(
                        colors: [
                            Color(red: 0.6, green: 0.5, blue: 0.4).opacity(0.7),
                            Color(red: 0.5, green: 0.4, blue: 0.35).opacity(0.6)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    style: StrokeStyle(
                        lineWidth: 2.5 / scale,
                        lineCap: .round,
                        lineJoin: .round
                    )
                )
                .shadow(color: Color.black.opacity(0.1), radius: 1 / scale, x: 0, y: 1 / scale)
            }
        }
    }
}