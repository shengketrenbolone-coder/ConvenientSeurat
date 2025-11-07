
.onLoad <- function(libname, pkgname) {
  proxy_port <- getOption("ConvenientSeurat.proxy_port")
  if (is.null(proxy_port)) {
    packageStartupMessage("ConvenientSeurat: 未在 options() 中指定端口，跳过代理设置。")
    packageStartupMessage(" (如需设置, 请在 library() 之前运行: options(ConvenientSeurat.proxy_port = [您的端口号]) )")
    packageStartupMessage(" (提示: 端口号在clash'猫猫'客户端设置中查看)")

  } else {
    if (is.numeric(proxy_port) && proxy_port > 0 && proxy_port <= 65535) {

      proxy_url <- paste0("http://127.0.0.1:", proxy_port)

      packageStartupMessage(paste("ConvenientSeurat: 正在设置全局 http_proxy/https_proxy 为:", proxy_url))
      Sys.setenv(http_proxy = proxy_url)
      Sys.setenv(https_proxy = proxy_url)

      packageStartupMessage("ConvenientSeurat: 正在配置 httr 和 curl 以禁用 SSL 验证...")

      # 尝试加载 httr 来配置它
      if (requireNamespace("httr", quietly = TRUE)) {
        httr::set_config(httr::use_proxy(url = "127.0.0.1", port = proxy_port))
        httr::set_config(httr::config(ssl_verifypeer = 0L, ssl_verifyhost = 0L))
      }

      # 配置 base R (例如 clusterProfiler 使用)
      options(download.file.method = 'curl', download.file.extra = '-k')

    } else {
      # 端口号无效
      packageStartupMessage(paste("ConvenientSeurat: 警告: options('ConvenientSeurat.proxy_port') 不是一个有效的端口号。已忽略。"))
    }
  }
}
