function [xOc,xRc,xRf] = readInputFiles
% Ask for the three input file names (without .txt) and read them.
% Files: columns Year Month Day (daily) or Year Month (monthly), then one
% column per variable; tab- or space-separated; a header line is optional.

fileIDOc = -1;
errmsgOc = '';
while fileIDOc < 0 
   disp(errmsgOc);
   filenameOc = input('Observed current climate file name: ', 's');
   disp(' ')
   filenameOc =[filenameOc,'.txt'];
   [fileIDOc,errmsgOc] = fopen(filenameOc);
end

fclose(fileIDOc);
xOc = readInputMatrix(filenameOc);

fileIDRc = -1;
errmsgRc = '';
while fileIDRc < 0 
   disp(errmsgRc);
   filenameRc = input('Raw modelled current climate file name: ', 's');
   disp(' ')
   filenameRc =[filenameRc,'.txt'];
   [fileIDRc,errmsgRc] = fopen(filenameRc);
end

fclose(fileIDRc);
xRc = readInputMatrix(filenameRc);

fileIDRf = -1;
errmsgRf = '';
while fileIDRf < 0 
   disp(errmsgRf);
   filenameRf = input('Raw modelled future climate file name: ', 's');
   disp(' ')
   filenameRf =[filenameRf,'.txt'];
   [fileIDRf,errmsgRf] = fopen(filenameRf);
end

fclose(fileIDRf);
xRf = readInputMatrix(filenameRf);

% end of code
end

function x = readInputMatrix(fname)
% Read a tab- or space-separated text file of numbers. A header line
% (e.g. "Year Mon Day Temp Rain RH") is allowed and is skipped.
x = readmatrix(fname, 'FileType', 'text');
x = x(~all(isnan(x), 2), :);   % drop a header line read as empty
end
