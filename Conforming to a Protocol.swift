struct CanonCamera: CameraProtocol {

    var brand: String = "Canon"

    func takePhoto() {
        print("Canon camera is taking a photo")
    }
}

let camera = CanonCamera()

print(camera.brand)
camera.takePhoto()