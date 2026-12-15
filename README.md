# QR Reader for Mac

Ever come across a QR code on your MacBook and wished you could scan it directly without reaching for your phone? This app makes that possible.

![Banner with the app logo and a colorful background](public/QR-Reader-for-Mac-Logo.jpg)

## Features

- Scan QR codes using your MacBook’s built-in camera
- Keep a searchable history of scanned codes
- Enhanced support for:
  - Website links (open directly in your browser)
  - Contact data in **vCard** format

Future versions may include more data types — contributions are welcome!

## How It Works

Simply launch the app, point your MacBook’s camera at a QR code, and the app will recognize it instantly. Your scans are stored in your history so you can revisit them at any time.

![Screenshot of the application which shows a qr code being scanned and the list of previously scanned codes.](public/QR-Reader-for-Mac-screenshot.jpg)

## Development

Open `QRead.xcodeproj` in Xcode and run the QRead scheme. The app uses Swift 6 and targets macOS 15.5 or later. Grant camera access to scan codes. The app requests Contacts access only when you choose Save.
