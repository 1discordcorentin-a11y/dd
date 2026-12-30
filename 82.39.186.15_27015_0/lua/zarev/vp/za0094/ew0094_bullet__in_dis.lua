-- oink.industries
-- lua source: lua/zarev/vp/za0094/ew0094_bullet__in_dis.lua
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
			r4 = A.RandomAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r4 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r7 + (-0.0))
			r7 = clamp(r10, 0.0, 1.0)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r4 > 0.0)
			r12 = (r5 > 0.0)
			r5 = r4
			if r10 then
				r4 = rsq(r2)
				r2 = r4
			else
				r2 = 0
			end
			r4 = r2
			if (not r10) then
				r4 = 0
			end
			K[24] = r4
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r5 = 0
			end
			K[17] = r5
			if r12 then
				r5 = rsq(r9)
				r9 = r5
			else
				r9 = 0
			end
			r5 = r9
			if r10 then
				r9 = (r4 * D[8][1])
				K[20] = r9
			else
				K[20] = 0
			end
			if r10 then
				r9 = (r4 * D[9][1])
				K[17] = r9
			end
			if r11 then
				r9 = (r8 * D[8][2])
				r13 = r9
			else
				r13 = 0
			end
			K[14] = r13
			if r11 then
				r13 = (r8 * D[9][2])
				r9 = r13
			else
				r9 = 0
			end
			r13 = (r7 + r6)
			K[13] = r9
			if r10 then
				r10 = (r4 * D[10][1])
				K[24] = r10
			end
			if r11 then
				r10 = (r8 * D[10][2])
				r2 = r10
			end
			K[25] = r2
			if (not r11) then
				K[25] = 0
			end
			if (not r11) then
				K[13] = 0
			end
			if (not r11) then
				K[14] = 0
			end
			if (not r12) then
				r5 = 0
			end
			K[15] = r5
			if r12 then
				r11 = (r5 * D[8][3])
				r2 = r11
			else
				r2 = 0
			end
			K[10] = r2
			if r12 then
				r2 = (r5 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r12 then
				r2 = (r5 * D[10][3])
				K[15] = r2
			end
			if (not r12) then
				K[10] = 0
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.ScaleAttr[4]
			r2 = (r1 + D[2][4])
			r1 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r10 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r9 = (r2 * r2)
			r6 = (r9 * 0)
			r9 = (r6 * 0.5)
			r7 = (r9 * (-1))
			r9 = (r6 * 0.5)
			r14 = (r9 * 0)
			r9 = (r6 * 0.5)
			r6 = (r9 * 0)
			r9 = fma(r2, r1, r6)
			r1 = fma(r2, r5, r7)
			r5 = fma(r2, r11, r14)
			r11 = (r3 >= 0)
			r2 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 1)
			r14 = (r11 and 1.0 or 0.0)
			r11 = fma(r9, r12, r10)
			r9 = fma(r1, r12, r8)
			r1 = (r3 + 0)
			r3 = (r11 * D[4][1])
			r8 = A.ScaleAttr[2]
			r10 = fma(r5, r12, r4)
			r4 = fma(r2, (-1), 1)
			r5 = fma(r2, (-1), 1)
			r12 = fma(r2, (-1), 1)
			r7 = (r11 * D[5][1])
			r6 = fma(r9, D[4][2], r3)
			r3 = (0.0 - r14)
			r15 = fma(r2, r3, r2)
			r3 = fma(r1, 9, 1)
			r2 = fma(r1, 9, 1)
			r16 = fma(r1, 9, 1)
			r1 = A.ScaleAttr[3]
			r17 = fma(r9, D[5][2], r7)
			r7 = fma(r10, D[4][3], r6)
			r6 = (r11 * D[6][1])
			r11 = fma(r3, r15, r4)
			r3 = fma(r2, r15, r5)
			r5 = fma(r16, r15, r12)
			r12 = fma(r10, D[5][3], r17)
			K[21] = (r7 + D[4][4])
			r7 = fma(r9, D[6][2], r6)
			r9 = fma(r14, 10, r11)
			r11 = fma(r14, 10, r3)
			r3 = fma(r14, 10, r5)
			K[11] = (r12 + D[5][4])
			r12 = (0.0 - W[17][1])
			r14 = (K[21] + r12)
			r12 = (r13 * r9)
			r13 = fma(r10, D[6][3], r7)
			r7 = (r11 * r8)
			r11 = (0.0 - W[17][2])
			r8 = (K[11] + r11)
			r11 = (r14 * r14)
			K[16] = (r12 * D[3][2])
			K[18] = (r13 + D[6][4])
			r13 = (r3 * r1)
			r3 = fma(r8, r8, r11)
			K[12] = (r7 * D[3][3])
			r7 = (0.0 - W[17][3])
			r8 = (K[18] + r7)
			K[9] = (r13 * D[3][4])
			r13 = fma(r8, r8, r3)
			r3 = sqrt(r13)
			r13 = mn(r3, 5)
			K[23] = (r13 * 0.20000000000000001)
			K[8] = (0.0 - K[21])
			K[19] = (0.0 - K[11])
			K[22] = (0.0 - K[18])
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
			r6 = (K[16] * r8)
			r8 = (K[12] * r5)
			r5 = (r6 * K[20])
			r9 = (K[9] * r7)
			r7 = (r6 * K[17])
			r10 = fma(r8, K[14], r5)
			r5 = (r6 * K[24])
			r6 = fma(r8, K[13], r7)
			r7 = fma(r9, K[10], r10)
			r10 = fma(r8, K[25], r5)
			r5 = fma(r9, K[7], r6)
			r6 = (K[21] + r7)
			r7 = fma(r9, K[15], r10)
			r9 = (K[11] + r5)
			r5 = (K[8] + r6)
			r6 = (K[18] + r7)
			r7 = (K[19] + r9)
			r9 = fma(K[23], r5, K[21])
			r5 = (K[22] + r6)
			r6 = fma(K[23], r7, K[11])
			r7 = fma(K[23], r5, K[18])
			r5 = (r9 * W[9][1])
			r10 = (r9 * W[10][1])
			r8 = (r9 * W[11][1])
			r11 = (r9 * W[8][1])
			r9 = fma(r6, W[9][2], r5)
			r5 = fma(r6, W[10][2], r10)
			r10 = fma(r6, W[11][2], r8)
			r8 = fma(r6, W[8][2], r11)
			r11 = fma(r7, W[9][3], r9)
			r9 = fma(r7, W[10][3], r5)
			r5 = fma(r7, W[11][3], r10)
			r10 = fma(r7, W[8][3], r8)
			r7 = (r11 + W[9][4])
			r11 = (r5 + W[11][4])
			r5 = (r10 + W[8][4])
			r10 = (r9 + W[10][4])
			r2 = r5
			r3 = r7
			r1 = r10
			r4 = r11
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

