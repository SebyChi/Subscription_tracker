class UsersController < ApplicationController
    def update_currency
        if current_user.update(preferred_currency: params[:user][:preferred_currency])
            redirect_back(fallback_location: root_path)
        else
            redirect_back(fallback_location: root_path)
        end
    end
end
