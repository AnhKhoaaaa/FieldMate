from indices.knowledge import load_crop


def test_load_crop_rotation_crops():
    for crop_name in ("lua", "dau_xanh", "bap"):
        params = load_crop(crop_name)
        assert params.crop == crop_name
        assert params.base_temp_c == 10.0
        assert len(params.stages) >= 3
        assert len(params.kc_by_day) >= 3
        assert params.heat_threshold_c >= 35.0
