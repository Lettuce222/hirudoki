module SystemViewport
  def resize_viewport(width, height)
    # Chromeのウィンドウ最小幅より狭い画面も、指定した表示領域で検証する。
    @viewport_browser = page.driver.browser
    @viewport_browser.execute_cdp("Emulation.setDeviceMetricsOverride", width:, height:, deviceScaleFactor: 1, mobile: false)
  end

  def reset_viewport
    @viewport_browser&.execute_cdp("Emulation.clearDeviceMetricsOverride")
  end
end
