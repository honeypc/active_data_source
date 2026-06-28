# frozen_string_literal: true

class ProjectsController < ApplicationController
  resource ProjectResource

  private

  def ads_permitted_params
    params.require(:project).permit(:name, :status, :organization_id)
  end
end
