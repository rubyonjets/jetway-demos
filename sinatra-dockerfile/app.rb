require "sinatra/base"

class DemoApp < Sinatra::Base
  get "/" do
    content_type :text
    ENV.fetch("DEMO_GREETING", "Hello from Sinatra on Jetway!")
  end
end
