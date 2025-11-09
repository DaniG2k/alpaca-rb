# frozen_string_literal: true

module Alpaca
  module Resources
    # Base class for all resource classes
    class Base
      attr_reader :client

      def initialize(client)
        @client = client
      end

      private

      # Delegates GET request to client
      def get(path, params: {})
        client.get(path, params: params)
      end

      # Delegates POST request to client
      def post(path, body: {})
        client.post(path, body: body)
      end

      # Delegates PATCH request to client
      def patch(path, body: {})
        client.patch(path, body: body)
      end

      # Delegates DELETE request to client
      def delete(path)
        client.delete(path)
      end
    end
  end
end
