-- oink.industries
-- lua source: lua/zarev/vp/za0092/ew0092_end__hikui_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r3 = A.ScaleAttr[1]
			r4 = A.ScaleAttr[2]
			r5 = A.ScaleAttr[3]
			r6 = (D[8][1] * D[8][1])
			r7 = fma(D[8][2], D[8][2], r6)
			r6 = (D[9][1] * D[9][1])
			r8 = (D[10][1] * D[10][1])
			r9 = fma(D[8][3], D[8][3], r7)
			r7 = fma(D[9][2], D[9][2], r6)
			r6 = A.ScaleAttr[4]
			r10 = fma(D[10][2], D[10][2], r8)
			r8 = sqrt(r9)
			r11 = mn(0.0, r2)
			r2 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r13 = A.LocalVecAttr[3]
			r14 = (r1 + D[2][4])
			r1 = fma(D[9][3], D[9][3], r7)
			r7 = fma(D[10][3], D[10][3], r10)
			r10 = sqrt(r1)
			r15 = sqrt(r7)
			r16 = (r11 + (-0.0))
			r11 = clamp(r16, 0.0, 1.0)
			r16 = r3
			r17 = r1
			r18 = (r14 * r14)
			r19 = (r4 * 1)
			r4 = (r8 > 0.0)
			r8 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r22 = (r5 * 1)
			r5 = (r11 + r3)
			r11 = r22
			r3 = r8
			r23 = r21
			r24 = (r18 * 0)
			if r4 then
				r18 = rsq(r9)
				r16 = r18
			end
			K[18] = (r10 > 0.0)
			r10 = r16
			r18 = (r15 > 0.0)
			r15 = (r5 * 1)
			r5 = (r24 * 0.5)
			r9 = (r5 * (-1))
			r5 = (r24 * 0.5)
			r25 = (r5 * 0)
			r5 = (r24 * 0.5)
			r24 = (r5 * 0)
			r5 = fma(r14, r12, r9)
			r12 = r14
			if K[18] then
				r9 = rsq(r1)
				r17 = r9
			end
			K[11] = (r15 * D[3][2])
			if r18 then
				r15 = rsq(r7)
				r12 = r15
			end
			r15 = fma(r14, r2, r24)
			r24 = fma(r14, r13, r25)
			if r4 then
				r14 = (r16 * D[8][1])
				r25 = r14
			else
				r25 = 1
			end
			K[9] = r25
			if (not r4) then
				K[9] = 0
			end
			K[13] = (r19 * D[3][3])
			r19 = fma(r15, r6, r8)
			K[22] = (r22 * D[3][4])
			r22 = fma(r5, r6, r20)
			if K[18] then
				K[16] = (r17 * D[8][2])
			end
			r5 = (r19 * D[4][1])
			r20 = r5
			if r4 then
				r8 = (r16 * D[10][1])
				r11 = r8
			end
			K[21] = r11
			if r4 then
				r11 = (r16 * D[9][1])
				r10 = r11
			end
			K[10] = r10
			if (not r4) then
				K[10] = 0
			end
			r10 = (r19 * D[5][1])
			if (not r4) then
				K[21] = 0
			end
			if r18 then
				r4 = (r12 * D[8][3])
				r3 = r4
			end
			r4 = fma(r24, r6, r21)
			K[8] = r3
			if (not r18) then
				K[8] = 0
			end
			r3 = (r19 * D[6][1])
			r19 = fma(r22, D[4][2], r5)
			r5 = r19
			if K[18] then
				K[14] = (r17 * D[9][2])
			end
			if K[18] then
				r24 = (r17 * D[10][2])
				r23 = r24
			end
			K[20] = r23
			if (not K[18]) then
				K[20] = 0
			end
			r23 = fma(r22, D[6][2], r3)
			r3 = fma(r22, D[5][2], r10)
			r10 = fma(r4, D[4][3], r19)
			if r18 then
				r19 = (r12 * D[9][3])
				r20 = r19
			end
			K[12] = r20
			if (not r18) then
				K[12] = 0
			end
			if r18 then
				r20 = (r12 * D[10][3])
				r5 = r20
			end
			K[19] = r5
			if (not r18) then
				K[19] = 0
			end
			r18 = fma(r4, D[6][3], r23)
			r23 = fma(r4, D[5][3], r3)
			K[15] = (r10 + D[4][4])
			K[17] = (r18 + D[6][4])
			K[7] = (r23 + D[5][4])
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
			r8 = r7
			r9 = fma(0.5, 0, r5)
			r5 = r9
			r10 = fma(0.5, (-1), r6)
			r6 = (K[11] * r9)
			if (not K[18]) then
				r5 = 0
			end
			r9 = (K[13] * r10)
			r10 = r5
			if K[18] then
				r10 = K[16]
			end
			r5 = (r6 * K[9])
			r11 = (K[22] * r7)
			r7 = fma(r9, r10, r5)
			if K[18] then
				r8 = K[14]
			end
			r10 = (r6 * K[10])
			r5 = r8
			if (not K[18]) then
				r5 = 0
			end
			r8 = (r6 * K[21])
			r6 = fma(r11, K[8], r7)
			r7 = fma(r9, r5, r10)
			r5 = fma(r9, K[20], r8)
			r9 = fma(r11, K[12], r7)
			r7 = fma(r11, K[19], r5)
			r11 = (K[15] + r6)
			r6 = (K[17] + r7)
			r7 = (K[7] + r9)
			r9 = (r11 * W[10][1])
			r5 = (r11 * W[9][1])
			r8 = (r11 * W[8][1])
			r10 = (r11 * W[11][1])
			r11 = fma(r7, W[10][2], r9)
			r9 = fma(r7, W[9][2], r5)
			r5 = fma(r7, W[8][2], r8)
			r8 = fma(r7, W[11][2], r10)
			r7 = fma(r6, W[10][3], r11)
			r11 = fma(r6, W[9][3], r9)
			r9 = fma(r6, W[8][3], r5)
			r5 = fma(r6, W[11][3], r8)
			r8 = (r7 + W[10][4])
			r7 = (r11 + W[9][4])
			r11 = (r9 + W[8][4])
			r9 = (r5 + W[11][4])
			r2 = r11
			r3 = r7
			r1 = r8
			r4 = r9
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

