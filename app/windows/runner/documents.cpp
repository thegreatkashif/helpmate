#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Foundation.Collections.h>
#include <winrt/Windows.Data.Pdf.h>
#include <winrt/Windows.Globalization.h>
#include <winrt/Windows.Graphics.Imaging.h>
#include <winrt/Windows.Media.Ocr.h>
#include <winrt/Windows.Storage.Streams.h>
#include <algorithm>
#include <thread>

namespace {
using namespace winrt::Windows;
using namespace Storage::Streams;
using namespace Graphics::Imaging;
using namespace Media::Ocr;
using Value = flutter::EncodableValue;
using Map = flutter::EncodableMap;

Value ReadPage(const Map& args) {
  InMemoryRandomAccessStream source;
  DataWriter writer(source);
  writer.WriteBytes(std::get<std::vector<uint8_t>>(args.at(Value("bytes"))));
  writer.StoreAsync().get();
  writer.DetachStream();
  source.Seek(0);
  int pages = 1;
  InMemoryRandomAccessStream raster;
  if (std::get<bool>(args.at(Value("pdf")))) {
    auto pdf = Data::Pdf::PdfDocument::LoadFromStreamAsync(source).get();
    pages = static_cast<int>(pdf.PageCount());
    auto page = pdf.GetPage(std::get<int32_t>(args.at(Value("index"))));
    auto size = page.Size();
    Data::Pdf::PdfPageRenderOptions options;
    if (size.Width > size.Height) options.DestinationWidth(2048);
    else options.DestinationHeight(2048);
    page.RenderToStreamAsync(raster, options).get();
    page.Close();
    raster.Seek(0);
  } else {
    raster = source;
  }
  auto decoder = BitmapDecoder::CreateAsync(raster).get();
  auto longest = (std::max)(decoder.PixelWidth(), decoder.PixelHeight());
  BitmapTransform transform;
  if (longest > 2560) {
    transform.ScaledWidth(static_cast<uint32_t>(decoder.PixelWidth() * 2560.0 / longest));
    transform.ScaledHeight(static_cast<uint32_t>(decoder.PixelHeight() * 2560.0 / longest));
  }
  auto bitmap = decoder.GetSoftwareBitmapAsync(
      BitmapPixelFormat::Bgra8, BitmapAlphaMode::Premultiplied, transform,
      ExifOrientationMode::RespectExifOrientation,
      ColorManagementMode::DoNotColorManage).get();
  auto language = std::get<bool>(args.at(Value("hindi"))) ? L"hi-IN" : L"en-US";
  auto engine = OcrEngine::TryCreateFromLanguage(Globalization::Language(language));
  if (!engine) engine = OcrEngine::TryCreateFromUserProfileLanguages();
  if (!engine) throw winrt::hresult_invalid_argument();
  auto result = engine.RecognizeAsync(bitmap).get();
  std::string text;
  for (const auto& line : result.Lines()) {
    text += winrt::to_string(line.Text()) + "\n";
  }
  return Value(Map{{Value("text"), Value(text)}, {Value("pages"), Value(pages)}});
}
}  // namespace

void RegisterDocuments(flutter::BinaryMessenger* messenger) {
  flutter::MethodChannel<Value> channel(messenger, "helpmate/document",
      &flutter::StandardMethodCodec::GetInstance());
  channel.SetMethodCallHandler([](const flutter::MethodCall<Value>& call,
      std::unique_ptr<flutter::MethodResult<Value>> result) {
    if (call.method_name() != "read" || !call.arguments()) {
      result->NotImplemented();
      return;
    }
    std::thread([args = *call.arguments(), reply = std::move(result)]() {
      try {
        winrt::init_apartment();
        auto page = ReadPage(std::get<Map>(args));
        winrt::uninit_apartment();
        reply->Success(page);
      } catch (...) {
        reply->Error("document");
      }
    }).detach();
  });
}
