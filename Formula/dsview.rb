class Dsview < Formula
  desc "GUI for DreamSourceLab logic analyzers and oscilloscopes"
  homepage "https://github.com/mrehkopf/DSView"
  # A commit on master: the v1.6.2 tag predates DSView's macOS app bundle.
  url "https://github.com/mrehkopf/DSView/archive/c8d69df924e221891631c8e7be2c9ca4db0d3242.tar.gz"
  version "1.6.2-20261219"
  sha256 "ae222b6b93e92d5e5513d43e4ee287c86727a534dadb7dc30ef81c9fc3f4dd4b"
  license "GPL-3.0-or-later"
  head "https://github.com/mrehkopf/DSView.git", branch: "master"

  depends_on "boost" => :build
  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "fftw"
  depends_on "glib"
  depends_on "libusb"
  depends_on :macos
  depends_on "python@3.13"
  depends_on "qtbase"
  depends_on "qtsvg"

  def install
    # The protocol decoders run in this Python; name it, so CMake doesn't
    # pick another one that happens to be installed.
    pyver = "3.13"
    framework = Formula["python@#{pyver}"].opt_frameworks/"Python.framework/Versions/#{pyver}"
    pylib = framework/"lib/libpython#{pyver}.dylib"
    pylib = framework/"Python" unless pylib.exist?

    args = %W[
      -DPython3_INCLUDE_DIR=#{framework}/include/python#{pyver}
      -DPython3_LIBRARY=#{pylib}
      -DCMAKE_INSTALL_RPATH_USE_LINK_PATH=ON
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    # DSView.app in the prefix, with its data in Contents/Resources.
    system "cmake", "--install", "build"

    # A script, not a symlink: DSView finds its data next to the real
    # executable inside the bundle.
    bin.write_exec_script prefix/"DSView.app/Contents/MacOS/DSView"
    bin.install_symlink prefix/"DSView.app/Contents/MacOS/dsview-ctl"
  end

  def caveats
    <<~EOS
      DSView.app is in #{opt_prefix}.
      To have it in Applications, link it there (delete the disk image's
      DSView.app there first, if it is there):
        ln -sfn #{opt_prefix}/DSView.app /Applications/DSView.app
      Spotlight may not list the link; see the tap's README for a copy instead.
    EOS
  end

  test do
    resources = prefix/"DSView.app/Contents/Resources"
    assert_path_exists resources/"res"
    assert_path_exists resources/"decoders"

    # Start DSView without a window and ask it, through its control socket,
    # for the demo device and the protocol decoders.
    ctl = (bin/"dsview-ctl").to_s
    sock = (testpath/"c.sock").to_s
    log = testpath/"dsview.log"
    pid = spawn (bin/"DSView").to_s, "--headless", "--control=#{sock}", [:out, :err] => log.to_s
    begin
      up = false
      60.times do
        up = quiet_system ctl, "-s", sock, "devices"
        break if up

        sleep 1
      end
      assert up, "DSView's control socket never answered:\n#{log.read}"
      assert_match "Demo Logic", shell_output("#{ctl} -s #{sock} devices")
      decoders = shell_output("#{ctl} -s #{sock} decoders").scan('"id":').size
      assert_operator decoders, :>=, 100, "only #{decoders} protocol decoders loaded"
      system ctl, "-s", sock, "quit"
      Process.wait(pid)
      pid = nil
    ensure
      if pid
        Process.kill("TERM", pid)
        Process.wait(pid)
      end
    end
    refute_match(/Traceback|Fatal Python error/, log.read)
  end
end
