function saveAllTablesDay(T, Tmon, Tseas, Tyr, i, file_name)
    % Open the text file for appending or writing
    if i == 1
        % For the first iteration, create a new file and overwrite existing content
        fid = fopen(file_name, 'w');
    else
        % For subsequent iterations, append to the file
        fid = fopen(file_name, 'a');
    end

    % Write a header to identify the variable (if needed)
    fprintf(fid, '\n--- Variable %d ---\n', i);

    % Write each table to the file with row names
    write_table_with_row_names(fid, T, 'Daily Statistics');
    write_table_with_row_names(fid, Tmon, 'Monthly Statistics');
    write_table_with_row_names(fid, Tseas, 'Seasonal Statistics');
    write_table_with_row_names(fid, Tyr, 'Annual Statistics');

    % Close the file
    fclose(fid);
end

% Helper function to write a table with row names

function write_table_with_row_names(fid, tbl, title)
    % Write the title of the table
    fprintf(fid, '\n%s:\n', title);

    % Write the row names as the first column
    row_names = tbl.Properties.RowNames;
    var_names = tbl.Properties.VariableNames;

    % Write the header row
    fprintf(fid, 'Stats\t%s\n', strjoin(var_names, '\t'));

    % Write the data row by row
    for r = 1:height(tbl)
        fprintf(fid, '%s\t', row_names{r}); % Write the row name
        fprintf(fid, '%.2f\t', tbl{r, :}); % Write the data values, formatted to 2 decimal places
        fprintf(fid, '\n');
    end
end
