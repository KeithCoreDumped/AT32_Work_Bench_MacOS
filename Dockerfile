# 1. 强制指定 x86_64 平台 (利用 Rosetta 运行)
FROM --platform=linux/amd64 ubuntu:22.04

# 避免安装过程中的交互式弹窗
ENV DEBIAN_FRONTEND=noninteractive

# 2. 替换国内源 (可选，为了构建速度)
RUN sed -i 's/archive.ubuntu.com/mirrors.ustc.edu.cn/g' /etc/apt/sources.list

# 3. 更新并安装基础 GUI 依赖
# 注意：很多 deb 包依赖不全，这里预装了一些常见的 X11 和字体库
RUN apt-get update && apt-get install -y \
    libgl1-mesa-glx \
    libglib2.0-0 \
    libxext6 \
    libxrender1 \
    libxtst6 \
    libx11-6 \
    libxi6 \
    fontconfig \
    fonts-wqy-microhei \
    x11-apps \
    libx11-xcb1 \
    libxcb-icccm4 \
    libxcb-image0 \
    libxcb-keysyms1 \
    libxcb-randr0 \
    libxcb-render-util0 \
    libxcb-render0 \
    libxcb-shape0 \
    libxcb-shm0 \
    libxcb-sync1 \
    libxcb-xfixes0 \
    libxcb-xinerama0 \
    libxcb-xkb1 \
    libxkbcommon-x11-0 \
    libdbus-1-3 \
    libgl1-mesa-glx \
    fontconfig \
    fonts-wqy-microhei \
    && rm -rf /var/lib/apt/lists/*

# 4. 拷贝并安装 .deb 文件
COPY vendor/ /tmp/vendor/
RUN apt-get update && \
    app_deb="$(find /tmp/vendor -maxdepth 1 -type f -name 'AT32_Work_Bench_Linux-x86_64_V*.deb' -printf '%T@ %p\n' | sort -nr | head -n 1 | cut -d' ' -f2-)" && \
    test -n "$app_deb" && \
    apt-get install -y "$app_deb" && \
    rm -rf /var/lib/apt/lists/* && \
    rm -rf /tmp/vendor

# 5. 设置工作目录 (可选)
WORKDIR /projects

# 6. 默认启动命令
CMD ["/usr/local/AT32_Work_Bench/AT32_Work_Bench.sh"]
