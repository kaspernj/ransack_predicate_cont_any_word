require "ransack"
require_relative "ransack_predicate_cont_any_word/version"

Ransack.configure do |config|
  config.add_predicate(
    "cont_any_word",
    arel_predicate: "matches_all",
    case_insensitive: true,
    formatter: proc { |v| v.scan(/"(.*?)"|(\S+)/).flatten.compact.map { |t| "%#{t.downcase}%" } },
    validator: proc { |v| v.present? },
    type: :string
  )
end

module RansackPredicateContAnyWord::CrossColumnContAnyWordPatch
  def arel_predicate
    return super unless cross_column_cont_any_word?

    search_columns = attributes.map do |attribute|
      # Ransack 6.1 prunes joins that its predicate does not mark as used.
      context.use_association(attribute.parent) if context.respond_to?(:use_association)
      attr_value_for_attribute(attribute)
    end
    grouped_predicates = cont_any_word_tokens.map do |token|
      search_columns.map { |column| column.matches(Arel::Nodes.build_quoted(token)) }.reduce(:or)
    end

    grouped_predicates.reduce(:and)
  end

private

  def cross_column_cont_any_word?
    predicate_name == "cont_any_word" &&
      combinator == Ransack::Constants::OR &&
      attributes.length > 1 &&
      cont_any_word_tokens.length > 1
  end

  def cont_any_word_tokens
    @cont_any_word_tokens ||= validated_values
      .map { |value| value.cast(predicate.type).to_s }
      .flat_map { |value| Array(predicate.format(value)) }
      .compact
  end
end

Ransack::Nodes::Condition.prepend(RansackPredicateContAnyWord::CrossColumnContAnyWordPatch)
