require "sinatra/base"

class DemoApp < Sinatra::Base
  get "/" do
    content_type :text
    "Hello from Sinatra!"
  end
end
