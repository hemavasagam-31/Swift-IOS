protocol Camera {
    func takePhoto()
}

protocol VideoRecorder {
    func recordVideo()
}

struct SonyCamera: Camera, VideoRecorder {

    func takePhoto() {
        print("Taking photo")
    }

    func recordVideo() {
        print("Recording video")
    }
}