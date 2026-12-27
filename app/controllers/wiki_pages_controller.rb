class WikiPagesController < ApplicationController
  def index
    @wiki_pages = WikiPage.order(:title)
  end

  def show
    @wiki_page = WikiPage.find_by!(slug: params[:id])
  end
end
