import SwiftUI
import MapKit

struct RouteMapView: View {
    let route: [CLLocationCoordinate2D]

    @State private var region = MKCoordinateRegion()

    var body: some View {
        Map {
            if route.count > 1 {
                MapPolyline(coordinates: route)
                    .stroke(.blue, lineWidth: 4)
            }
        }
        .onAppear {
            if let first = route.first {
                region = MKCoordinateRegion(
                    center: first,
                    span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                )
            }
        }
        .frame(height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}
