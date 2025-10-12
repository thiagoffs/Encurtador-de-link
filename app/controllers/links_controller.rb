# app/controllers/links_controller.rb

class LinksController < ApplicationController
  # Ação para a página inicial
  def index
    # Cria um objeto 'Link' novo e vazio para o formulário poder usar
    @link = Link.new

    # Busca no banco de dados apenas os links que pertencem à sessão do usuário atual
   # @links = Link.where(user_id: Current.user.id).order(created_at: :desc)
    @links = Current.user.links.order(created_at: :desc)
  end

  # Ação para receber os dados do formulário e criar um novo link
  def create
    @link = Link.new(link_params)
    # Associa o novo link com o ID da sessão do usuário que o criou
    @link.user = Current.user

    if @link.save
      # Se salvou com sucesso, volta para a página inicial com uma mensagem
      redirect_to root_path, notice: "Link encurtado com sucesso!"
    else
      # Se deu erro, renderiza a página 'index' novamente para mostrar os erros
      @links = Link.where(session_id: session.id.to_s).order(created_at: :desc)
      render :index, status: :unprocessable_entity
    end
  end

  # Ação para redirecionar o link curto para a URL original
  def redirect
    # Procura no banco de dados um link com o 'short_code' que veio na URL
    link = Link.find_by(short_code: params[:short_code])

    if link
      # Se encontrou, incrementa a contagem de cliques e redireciona o navegador
      link.increment!(:clicks_count)
      redirect_to link.original_url, allow_other_host: true, status: :moved_permanently
    else
      # Se não encontrou, mostra uma página de erro 404 (Não encontrado)
      render file: "#{Rails.root}/public/404.html", layout: false, status: :not_found
    end
  end

  private # Métodos abaixo só podem ser usados dentro deste controller

  # Define quais parâmetros do formulário são permitidos (uma medida de segurança)
  def link_params
    params.require(:link).permit(:original_url)
  end
end