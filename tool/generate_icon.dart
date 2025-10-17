import 'dart:io';
import 'package:image/image.dart' as img;

// Generates a simple round play icon PNG at assets/app_icon.png
// Background: dark gray circle, Foreground: white play triangle
void main() async {
  const size = 1024;
  final image = img.Image(width: size, height: size);

  // Transparent background
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));

  // Draw circle background
  final bgColor = img.ColorRgba8(33, 33, 33, 255); // dark gray
  img.fillCircle(
    image,
    x: size ~/ 2,
    y: size ~/ 2,
    radius: (size * 0.45).toInt(),
    color: bgColor,
  );

  // Draw play triangle
  final triColor = img.ColorRgba8(255, 255, 255, 255);
  final cx = size / 2;
  final cy = size / 2;
  final r = size * 0.28;
  final p1 = img.Point(cx - r * 0.6, cy - r);
  final p2 = img.Point(cx - r * 0.6, cy + r);
  final p3 = img.Point(cx + r, cy);
  img.fillPolygon(
    image,
    vertices: [p1, p2, p3],
    color: triColor,
  );

  // Ensure assets directory exists
  final assetsDir = Directory('assets');
  if (!assetsDir.existsSync()) {
    assetsDir.createSync(recursive: true);
  }
  final file = File('assets/app_icon.png');
  await file.writeAsBytes(img.encodePng(image));
  stdout.writeln('Generated ${file.path}');
}
