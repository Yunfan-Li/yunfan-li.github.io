require "cgi"
require "fileutils"

# Keep bookmarks on the former GitHub Pages site working after the move.
module HomepageRedirect
  DESTINATION = "https://yunfan-li.haleamber256.chatgpt.site"

  def self.write(site_dir)
    routes = %w[index.html cv/index.html publications/index.html news/index.html repositories/index.html]
    Dir.glob(File.join(site_dir, "news", "*", "index.html")).sort.each do |file|
      routes << file.delete_prefix(site_dir + "/")
    end

    routes.each do |route|
      target = CGI.escapeHTML(DESTINATION + "/" + route.delete_suffix("index.html"))
      file = File.join(site_dir, route)
      FileUtils.mkdir_p(File.dirname(file))
      File.write(file, <<~HTML)
        <!doctype html>
        <html lang="en">
        <head>
          <meta charset="utf-8">
          <meta name="viewport" content="width=device-width, initial-scale=1">
          <title>Yunfan Li · Homepage moved</title>
          <link rel="canonical" href="#{target}">
          <script>
            const target = new URL(document.querySelector('link[rel="canonical"]').href);
            target.search = window.location.search;
            target.hash = window.location.hash;
            window.location.replace(target.href);
          </script>
          <noscript><meta http-equiv="refresh" content="0; url=#{target}"></noscript>
        </head>
        <body>
          <p>Yunfan Li’s homepage has moved. <a href="#{target}">Continue to this page on the new site</a>.</p>
        </body>
        </html>
      HTML
    end
  end
end

if __FILE__ == $PROGRAM_NAME
  HomepageRedirect.write(File.expand_path(ARGV.fetch(0)))
else
  Jekyll::Hooks.register :site, :post_write do |site|
    if Jekyll.env == "production" && site.config["url"] == "https://yunfan-li.github.io"
      HomepageRedirect.write(site.dest)
    end
  end
end
