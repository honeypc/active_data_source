# frozen_string_literal: true

class OrganizationsController < ApplicationController
  resource OrganizationResource

  private

  def ads_permitted_params
    params.require(:organization).permit(:name, :code, :plan)
  end
end
