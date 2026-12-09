# Jetway Demos

`sinatra/` is a small Rack app for trying Ruby buildpack detection. Use that
directory as the app root when running `pack`.

To run it locally:

    cd sinatra
    bundle install
    bundle exec rackup

Open `http://localhost:9292/` to see `Hello from Sinatra!`.
