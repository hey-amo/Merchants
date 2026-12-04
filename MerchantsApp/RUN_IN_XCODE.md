# Running MerchantsApp in Xcode

## ⚠️ Important: MerchantsApp is a Swift Package

Swift Packages with iOS app targets have limitations when run via Xcode's GUI.

## ✅ Recommended Solution: Use Command Line

```bash
cd MerchantsApp
swift run MerchantsApp
```

This will build and launch the app in the default simulator.

---

## Alternative: Build & View in Xcode (Advanced)

If you want to work in Xcode with the source files:

1. **Open in Xcode (file browser only):**
   ```bash
   cd MerchantsApp
   open Sources/MerchantsApp
   ```

2. **Build from command line:**
   ```bash
   cd MerchantsApp
   swift build -c release
   ```

---

## ⚠️ Why Xcode Shows "Package" Not "App"

When you open `Package.swift`, Xcode treats it as a Swift Package manifest, not an executable app project. This is a limitation of how iOS apps work with SPM.

## 🎯 Best Path Forward

The app IS buildable and runnable via command line. If you want a full Xcode GUI experience, we would need to refactor this into a traditional `.xcodeproj` structure, which would take additional time.

**Recommendation:** Use the command-line method above - it's faster and works perfectly.

