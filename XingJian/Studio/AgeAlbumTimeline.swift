enum AgeAlbumTimeline {
    static let youngest = 13
    static let oldest = 80
    static let midpoint = 0.5
    static let supportedAges = youngest...oldest

    static func age(at position: Double, currentAge: Int) -> Int {
        let base = min(max(currentAge, youngest), oldest)
        let progress = min(max(position, 0), 1)
        if progress < midpoint {
            return youngest + Int((progress * 2 * Double(base - youngest)).rounded())
        }
        return base + Int(((progress - midpoint) * 2 * Double(oldest - base)).rounded())
    }

    static func previewOpacity(at position: Double) -> Double {
        min(abs(position - midpoint) / midpoint, 1)
    }

    static func prompt(currentAge: Int, targetAge: Int) -> String {
        """
        编辑参考照片，将主要人物从约 \(currentAge) 岁自然地呈现为约 \(targetAge) 岁。
        根据目标年龄调整眉眼周围、皮肤、脸部轮廓及头发的年龄特征。保持人物的辨识度、自然五官、表情和姿态。
        保留参考图的衣着、背景、取景、光线和摄影质感。以写实的人像照片呈现，不要添加文字、边框或水印。
        """
    }
}
