# frozen_string_literal: true

class UsersController < ApplicationController
  resource UserResource

  private

  def ads_permitted_params
    params.require(:user).permit(:name, :email, :status, :role, :age, :organization_id)
  end
end
