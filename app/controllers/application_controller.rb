class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting import maps
  allow_browser versions: :modern
end
