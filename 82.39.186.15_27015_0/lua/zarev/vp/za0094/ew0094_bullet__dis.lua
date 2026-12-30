-- oink.industries
-- lua source: lua/zarev/vp/za0094/ew0094_bullet__dis.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = (r6 > 0.0)
			r6 = sqrt(r8)
			r10 = (r2 > 0.0)
			r11 = A.ScaleAttr[1]
			r12 = mn(0.0, r4)
			r4 = r2
			r2 = r8
			if r9 then
				r13 = rsq(r7)
				r7 = r13
			else
				r7 = 0
			end
			r13 = (r6 > 0.0)
			r6 = r7
			if r10 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = (r12 + (-0.0))
			r12 = clamp(r7, 0.0, 1.0)
			r7 = r5
			if (not r9) then
				r6 = 0
			end
			K[19] = r6
			if (not r10) then
				r7 = 0
			end
			K[24] = r7
			if r13 then
				r5 = rsq(r8)
				r4 = r5
			end
			if r9 then
				r5 = (r6 * D[8][1])
				K[13] = r5
			else
				K[13] = 0
			end
			if r9 then
				r5 = (r6 * D[9][1])
				K[25] = r5
			else
				K[25] = 0
			end
			if r10 then
				r5 = (r7 * D[8][2])
				r8 = r5
			else
				r8 = 0
			end
			K[8] = r8
			if r10 then
				r8 = (r7 * D[9][2])
				r5 = r8
			else
				r5 = 0
			end
			r8 = (r12 + r11)
			K[15] = r5
			if r9 then
				r9 = (r6 * D[10][1])
				K[19] = r9
			end
			if r10 then
				r9 = (r7 * D[10][2])
				K[24] = r9
			end
			if (not r10) then
				K[15] = 0
			end
			if (not r10) then
				K[8] = 0
			end
			if (not r13) then
				r2 = 0
			end
			K[12] = r2
			if r13 then
				r2 = (r4 * D[8][3])
				K[10] = r2
			else
				K[10] = 0
			end
			if r13 then
				r2 = (r4 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r13 then
				r13 = (r4 * D[10][3])
				K[12] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.ScaleAttr[4]
			r4 = (r1 + D[2][4])
			r1 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r9 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			r5 = (r4 * r4)
			r12 = (r5 * 0)
			r5 = (r12 * 0.5)
			r11 = (r5 * 0)
			r5 = (r12 * 0.5)
			r14 = (r5 * (-1))
			r5 = (r12 * 0.5)
			r12 = (r5 * 0)
			r5 = fma(r4, r1, r11)
			r11 = fma(r4, r2, r14)
			r2 = fma(r4, r10, r12)
			r10 = fma(r5, r13, r9)
			r5 = fma(r11, r13, r7)
			r11 = A.ScaleAttr[2]
			r7 = (r3 >= 0)
			r9 = (r7 and 1.0 or 0.0)
			r7 = (r3 >= 1)
			r12 = (r7 and 1.0 or 0.0)
			r7 = (r3 + 0)
			r3 = (r10 * D[4][1])
			r4 = fma(r2, r13, r6)
			r6 = fma(r9, 0, 0)
			r13 = fma(r9, 0, 0)
			r2 = fma(r9, 0, 0)
			r14 = (0.0 - r12)
			r1 = fma(r9, r14, r9)
			r9 = fma(r7, 8.8500003814697266, 0)
			r14 = (r10 * D[5][1])
			r15 = fma(r5, D[4][2], r3)
			r3 = fma(r7, 8.8500003814697266, 0)
			r16 = A.ScaleAttr[3]
			r17 = fma(r7, 8.8500003814697266, 0)
			r7 = (r10 * D[6][1])
			r10 = fma(r9, r1, r6)
			r9 = fma(r5, D[5][2], r14)
			r14 = fma(r4, D[4][3], r15)
			r15 = fma(r3, r1, r13)
			r3 = fma(r17, r1, r2)
			r2 = fma(r5, D[6][2], r7)
			r5 = fma(r12, 8.8500003814697266, r10)
			r10 = fma(r4, D[5][3], r9)
			K[20] = (r14 + D[4][4])
			r14 = fma(r12, 8.8500003814697266, r15)
			r15 = fma(r12, 8.8500003814697266, r3)
			r3 = (r8 * r5)
			K[9] = (r10 + D[5][4])
			r10 = (0.0 - W[17][1])
			r5 = (K[20] + r10)
			r10 = fma(r4, D[6][3], r2)
			r2 = (r14 * r11)
			K[18] = (r3 * D[3][2])
			r3 = (0.0 - W[17][2])
			r11 = (K[9] + r3)
			r3 = (r5 * r5)
			K[21] = (r10 + D[6][4])
			r10 = (r15 * r16)
			K[14] = (r2 * D[3][3])
			r2 = fma(r11, r11, r3)
			r11 = (0.0 - W[17][3])
			r3 = (K[21] + r11)
			K[23] = (r10 * D[3][4])
			r10 = fma(r3, r3, r2)
			r2 = sqrt(r10)
			r10 = mn(r2, 2)
			K[16] = (r10 * 0.5)
			K[11] = (0.0 - K[20])
			K[22] = (0.0 - K[9])
			K[17] = (0.0 - K[21])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[18] * r8)
			r8 = (K[14] * r5)
			r5 = (r6 * K[13])
			r9 = (r6 * K[25])
			r10 = (K[23] * r7)
			r7 = (r6 * K[19])
			r6 = fma(r8, K[8], r5)
			r5 = fma(r8, K[15], r9)
			r9 = fma(r8, K[24], r7)
			r8 = fma(r10, K[10], r6)
			r6 = fma(r10, K[7], r5)
			r5 = fma(r10, K[12], r9)
			r10 = (K[20] + r8)
			r8 = (K[9] + r6)
			r6 = (K[21] + r5)
			r5 = (K[11] + r10)
			r10 = (K[22] + r8)
			r8 = (K[17] + r6)
			r6 = fma(K[16], r5, K[20])
			r5 = fma(K[16], r10, K[9])
			r10 = fma(K[16], r8, K[21])
			r8 = (r6 * W[9][1])
			r9 = (r6 * W[8][1])
			r7 = fma(r5, W[9][2], r8)
			r8 = fma(r5, W[8][2], r9)
			r9 = (r6 * W[10][1])
			r11 = fma(r10, W[9][3], r7)
			r7 = (r6 * W[11][1])
			r6 = fma(r10, W[8][3], r8)
			r8 = fma(r5, W[10][2], r9)
			r9 = (r11 + W[9][4])
			r11 = fma(r5, W[11][2], r7)
			r7 = (r6 + W[8][4])
			r6 = fma(r10, W[10][3], r8)
			r8 = fma(r10, W[11][3], r11)
			r10 = (r6 + W[10][4])
			r6 = (r8 + W[11][4])
			r2 = r7
			r3 = r9
			r1 = r10
			r4 = r6
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

