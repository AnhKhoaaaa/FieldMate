import '../data/models.dart';

/// Satellite crop guess for the field (idea doc §3.4). Reads the pipeline's `crop_group` index
/// (pipeline/indices/crop_type.py); if the file lacks it, uses the crop in the `season` block as before.
class CropGuess {
  const CropGuess({this.crop, this.group, this.reason});

  /// Catalog crop code (`lua`, `dau_xanh`, `bap`) when the guess reaches a crop; null when only the group is known.
  final String? crop;

  /// Crop group seen by the satellite: `lua`, `cay_mau`, `cay_lau_nam`, `mia`, `mat_nuoc`, `dat_trong`. Null if unknown.
  final String? group;

  /// Plain-language reason from the pipeline, e.g. "ảnh vệ tinh thấy ruộng ngập nước đầu vụ rồi cây xanh lên".
  final String? reason;

  /// The satellite sees an upland crop but cannot tell beans from corn yet.
  bool get upland => group == 'cay_mau';

  /// The satellite sees this is not a short-cycle crop field (pond, orchard, sugarcane, bare land).
  bool get notField => const {'mat_nuoc', 'cay_lau_nam', 'mia', 'dat_trong'}.contains(group);
}

CropGuess cropGuessOf(DailyIndices? data) {
  final ind = data?['crop_group'];
  final group = ind?.value is String ? ind!.value as String : null;
  if (group == null || group == 'chua_ro') return CropGuess(crop: data?.season?.crop);
  final reason = ind!.confidence.reason.isEmpty ? null : ind.confidence.reason;
  return CropGuess(crop: group == 'lua' ? 'lua' : null, group: group, reason: reason);
}
