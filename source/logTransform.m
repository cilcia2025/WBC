function logTransformedData = logTransform(data)
    % Logarithmic Transformation Function
    % Arguments:
    % data   - Input dataset (vector)
    % offset - A small positive constant to shift data and avoid log of zero or negative values
    
    % Apply log transformation
    logTransformedData = log10(data + 101);
end
