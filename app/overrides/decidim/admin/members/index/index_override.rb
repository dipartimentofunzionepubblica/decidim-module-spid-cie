# frozen_string_literal: true

# Aggiunge i badge SPID/CIE alla tabella dei membri
# degli spazi partecipativi in Decidim 0.32.2.

Deface::Override.new(
  virtual_path: "decidim/admin/members/index",
  name: "add-spid-cie-badge-header-to-members",
  insert_before: "table.table-list thead tr th:last-child"
) do
  '<th><%= t("decidim.admin.officializations.index.badge") %></th>'
end

Deface::Override.new(
  virtual_path: "decidim/admin/members/index",
  name: "add-spid-cie-badges-to-members",
  insert_before: "table.table-list tbody tr td.table-list__actions"
) do
  '<td>
    <%= member.user.must_log_with_spid? ? spid_icon : "" %>
    <%= member.user.must_log_with_cie? ? cie_icon : "" %>
  </td>'
end
