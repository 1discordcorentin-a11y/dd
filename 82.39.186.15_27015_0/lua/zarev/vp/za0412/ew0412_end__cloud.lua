-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_end__cloud.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22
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
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r4 = rsq(r7)
				r7 = r4
			else
				r7 = 0
			end
			r4 = r7
			if (not r10) then
				r4 = 0
			end
			K[21] = r4
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[11] = r7
			if (not r2) then
				r5 = 0
			end
			K[16] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r4 * D[8][1])
				K[20] = r6
			else
				K[20] = 0
			end
			if r10 then
				r6 = (r4 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[14] = r6
			else
				K[14] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[17] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[13] = r9
			else
				K[13] = 0
			end
			if r10 then
				r10 = (r4 * D[10][1])
				K[21] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[11] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[16] = r11
			end
			if (not r2) then
				K[17] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = (r3 + 0)
			r11 = (r3 >= 0.11999999731779099)
			r5 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0.27000001072883606)
			r7 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r7)
			r10 = fma(r5, r11, r5)
			r11 = fma(r2, 2.3333331470688141, 1)
			r4 = fma(r2, 2.3333331470688141, 1)
			r9 = fma(r2, 2.3333331470688141, 1)
			r2 = (r3 >= 0)
			r6 = (r2 and 1.0 or 0.0)
			r2 = (r3 + (-0.11999999731779099))
			r12 = (r3 + (-0.27000001072883606))
			r13 = fma(r6, (-1), 1)
			r14 = fma(r6, (-1), 1)
			r15 = fma(r6, (-1), 1)
			r16 = (0.0 - r5)
			r5 = fma(r6, r16, r6)
			r6 = fma(0.79999996026357378, r2, 1.2799999713897705)
			r16 = fma(0.79999996026357378, r2, 1.2799999713897705)
			r17 = fma(0.79999996026357378, r2, 1.2799999713897705)
			r2 = fma(0.24000027656558473, r12, 1.3999999761581421)
			r18 = fma(0.24000027656558473, r12, 1.3999999761581421)
			r19 = fma(r4, r5, r14)
			r4 = fma(r11, r5, r13)
			r13 = A.ScaleAttr[2]
			r11 = fma(0.24000027656558473, r12, 1.3999999761581421)
			r12 = (r3 >= 0.51999998092651367)
			r14 = (r12 and 1.0 or 0.0)
			r12 = (r3 + (-0.51999998092651367))
			r20 = fma(r9, r5, r15)
			r9 = A.ScaleAttr[3]
			r15 = fma(r16, r10, r19)
			r16 = fma(r6, r10, r4)
			r4 = A.ScaleAttr[4]
			r6 = (0.0 - r14)
			r19 = fma(r7, r6, r7)
			r6 = fma(r12, 0.083333250549107771, 1.4600000381469727)
			r7 = fma(r12, 0.083333250549107771, 1.4600000381469727)
			r5 = fma(r17, r10, r20)
			r17 = fma(r12, 0.083333250549107771, 1.4600000381469727)
			r12 = (r3 >= 1)
			r3 = (r12 and 1.0 or 0.0)
			r12 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r20 = A.LocalVecAttr[3]
			r21 = (r1 + D[2][4])
			r1 = fma(r2, r19, r16)
			r2 = fma(r18, r19, r15)
			r15 = A.LocalPosAttr[1]
			r18 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r22 = fma(r11, r19, r5)
			r19 = (r21 * r21)
			r5 = (0.0 - r3)
			r11 = fma(r14, r5, r14)
			r5 = (r19 * 0)
			r19 = fma(r6, r11, r1)
			r1 = fma(r7, r11, r2)
			r2 = fma(r17, r11, r22)
			r11 = (r5 * 0.5)
			r22 = (r11 * (-1))
			r11 = (r5 * 0.5)
			r17 = (r11 * 0)
			r11 = fma(r3, 1.5, r19)
			r19 = fma(r3, 1.5, r1)
			r1 = (r5 * 0.5)
			r5 = (r1 * 0)
			r1 = fma(r21, r12, r5)
			r12 = (r8 * r11)
			r11 = (r19 * r13)
			r19 = fma(r21, r10, r22)
			r10 = fma(r3, 1.5, r2)
			r2 = fma(r21, r20, r17)
			r17 = fma(r1, r4, r15)
			K[19] = (r12 * D[3][2])
			K[18] = (r11 * D[3][3])
			r11 = fma(r19, r4, r18)
			r19 = (r10 * r9)
			r9 = fma(r2, r4, r16)
			r16 = (r17 * D[6][1])
			r4 = (r17 * D[4][1])
			r2 = (r17 * D[5][1])
			K[10] = (r19 * D[3][4])
			r19 = fma(r11, D[6][2], r16)
			r16 = fma(r11, D[4][2], r4)
			r4 = fma(r11, D[5][2], r2)
			r11 = fma(r9, D[4][3], r16)
			r16 = fma(r9, D[6][3], r19)
			r19 = fma(r9, D[5][3], r4)
			K[9] = (r11 + D[4][4])
			K[15] = (r16 + D[6][4])
			K[12] = (r19 + D[5][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[19] * r8)
			r8 = (K[18] * r5)
			r5 = (r6 * K[20])
			r9 = (r6 * K[21])
			r10 = (r6 * K[8])
			r6 = (K[10] * r7)
			r7 = fma(r8, K[14], r5)
			r5 = fma(r8, K[11], r9)
			r9 = fma(r8, K[7], r10)
			r10 = fma(r6, K[17], r7)
			r7 = fma(r6, K[16], r5)
			r5 = fma(r6, K[13], r9)
			r6 = (K[9] + r10)
			r10 = (K[15] + r7)
			r7 = (K[12] + r5)
			r5 = (r6 * W[10][1])
			r9 = (r6 * W[8][1])
			r8 = (r6 * W[11][1])
			r11 = (r6 * W[9][1])
			r6 = fma(r7, W[10][2], r5)
			r5 = fma(r7, W[8][2], r9)
			r9 = fma(r7, W[9][2], r11)
			r11 = fma(r10, W[10][3], r6)
			r6 = fma(r10, W[8][3], r5)
			r5 = fma(r7, W[11][2], r8)
			r7 = fma(r10, W[9][3], r9)
			r9 = (r11 + W[10][4])
			r11 = fma(r10, W[11][3], r5)
			r10 = (r6 + W[8][4])
			r6 = (r7 + W[9][4])
			r7 = (r11 + W[11][4])
			r3 = r10
			r4 = r6
			r1 = r9
			r2 = r7
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

