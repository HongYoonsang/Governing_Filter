function output = governing_filter2(Input, r, K, bias)
[row, col] = size(Input);
inner = zeros(row, col);
mask = ones(row, col); mask(r+1:row-r, r+1:col-r) = 0;
padding = mask .* Input;
for i= r+1:row-r
    for j = r+1:col-r
        window = Input(i-r:i+r, j-r:j+r);
        inner(i,j) = calc(window, K, bias);
    end
end
output = padding + inner;
end


function output = calc(window, K, bias)
sorted = sort(window(:));
cha = sorted(2:end) - sorted(1:end-1);    
disconnection = cha > K * sorted(1:end-1) + bias;      % +0.04는, 값이 0에 가까운 픽셀값에서 solidarity가 0에 수렴화는 것을 방지하기 위한 작은 값.

cut_index = find(disconnection);
group = cell(1, numel(cut_index)+1);
group_num = 0;
last = 1; 
for i = cut_index'
    group_num = group_num + 1;
    group{1, group_num} = sorted(last:i);
    last = i + 1;
end
group{1, end+1} = sorted(last:end);

governing_group = [0, 0];  %[그룹번호, 그룹원수]
for i = 1:numel(group)
    num_of_el = numel(group{i});
    if num_of_el > governing_group(2)
        governing_group = [i, num_of_el];
    end
end
output = mean(group{governing_group(1)});
% output = median(group{governing_group(1)});
end




