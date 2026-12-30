-- oink.industries
-- lua source: lua/zarev/vp/za0250/ew0250_end__hikui_soto.lua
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
			r7 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r10 = (D[9][1] * D[9][1])
			r11 = fma(D[8][2], D[8][2], r6)
			r6 = (D[10][1] * D[10][1])
			r12 = fma(D[9][2], D[9][2], r10)
			r10 = (r1 + D[2][4])
			r1 = fma(D[8][3], D[8][3], r11)
			r11 = fma(D[10][2], D[10][2], r6)
			r6 = A.ScaleAttr[4]
			r13 = sqrt(r1)
			r14 = fma(D[9][3], D[9][3], r12)
			r12 = sqrt(r14)
			r15 = fma(D[10][3], D[10][3], r11)
			r11 = sqrt(r15)
			r16 = (r13 > 0.0)
			r13 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r18 = A.LocalPosAttr[3]
			r19 = (r12 > 0.0)
			r12 = r1
			r20 = r13
			r21 = r4
			r22 = r15
			r23 = (r10 * r10)
			r24 = mn(0.0, r2)
			if r16 then
				r2 = rsq(r1)
				r12 = r2
			end
			K[21] = (r11 > 0.0)
			r11 = r12
			r2 = (r23 * 0)
			r23 = (r24 + (-0.0))
			r24 = clamp(r23, 0.0, 1.0)
			r23 = (r2 * 0.5)
			r1 = (r23 * (-1))
			r23 = (r2 * 0.5)
			r25 = (r23 * 0)
			r23 = (r24 + r3)
			r24 = r23
			r3 = (r2 * 0.5)
			r2 = (r3 * 0)
			r3 = (r23 * 1)
			if r19 then
				r23 = rsq(r14)
				r14 = r23
			else
				r14 = 0
			end
			r23 = fma(r10, r7, r2)
			if K[21] then
				r2 = rsq(r15)
				r15 = r2
			else
				r15 = 1
			end
			r2 = (r4 * 1)
			r4 = fma(r10, r8, r1)
			r1 = fma(r10, r9, r25)
			r10 = (r5 * 1)
			K[19] = (r3 * D[3][2])
			r3 = r10
			if r16 then
				r5 = (r12 * D[8][1])
				r24 = r5
			end
			K[11] = (r2 * D[3][3])
			K[13] = r24
			if (not r16) then
				K[13] = 0
			end
			r24 = fma(r23, r6, r13)
			if r16 then
				r23 = (r12 * D[10][1])
				r20 = r23
			end
			K[20] = r20
			if r16 then
				r20 = (r12 * D[9][1])
				r21 = r20
			end
			K[14] = (r10 * D[3][4])
			K[12] = r21
			if r19 then
				r21 = (r14 * D[8][2])
				r11 = r21
			end
			K[22] = r11
			if (not r19) then
				K[22] = 0
			end
			if (not r16) then
				K[20] = 0
			end
			if (not r16) then
				K[12] = 0
			end
			if K[21] then
				r16 = (r15 * D[8][3])
				r22 = r16
			end
			K[10] = r22
			if (not K[21]) then
				K[10] = 0
			end
			r22 = fma(r4, r6, r17)
			r17 = (r24 * D[4][1])
			r4 = r17
			if r19 then
				r16 = (r14 * D[9][2])
				r3 = r16
			end
			K[7] = r3
			if (not r19) then
				K[7] = 0
			end
			r3 = fma(r1, r6, r18)
			r18 = fma(r22, D[4][2], r17)
			r17 = (r24 * D[5][1])
			r6 = fma(r3, D[4][3], r18)
			r18 = (r24 * D[6][1])
			r24 = fma(r22, D[5][2], r17)
			r1 = r17
			if r19 then
				r17 = (r14 * D[10][2])
				r4 = r17
			end
			K[18] = r4
			if (not r19) then
				K[18] = 0
			end
			if K[21] then
				K[8] = (r15 * D[9][3])
			end
			r19 = fma(r22, D[6][2], r18)
			r22 = fma(r3, D[5][3], r24)
			K[17] = (r6 + D[4][4])
			if K[21] then
				r6 = (r15 * D[10][3])
				r1 = r6
			end
			K[16] = r1
			if (not K[21]) then
				K[16] = 0
			end
			r1 = fma(r3, D[6][3], r19)
			K[15] = (r22 + D[5][4])
			K[9] = (r1 + D[6][4])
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
			r8 = r7
			r9 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[19] * r9)
			r9 = (K[11] * r5)
			r5 = (r6 * K[13])
			r10 = (K[14] * r7)
			r7 = fma(r9, K[22], r5)
			r5 = (r6 * K[20])
			r11 = (r6 * K[12])
			r6 = fma(r10, K[10], r7)
			r7 = fma(r9, K[7], r11)
			if K[21] then
				r8 = K[8]
			end
			r11 = r8
			if (not K[21]) then
				r11 = 0
			end
			r8 = fma(r9, K[18], r5)
			r9 = fma(r10, r11, r7)
			r7 = (K[17] + r6)
			r6 = fma(r10, K[16], r8)
			r8 = (K[15] + r9)
			r9 = (r7 * W[11][1])
			r10 = (r7 * W[10][1])
			r11 = (r7 * W[9][1])
			r5 = (r7 * W[8][1])
			r7 = (K[9] + r6)
			r6 = fma(r8, W[11][2], r9)
			r9 = fma(r8, W[10][2], r10)
			r10 = fma(r8, W[9][2], r11)
			r11 = fma(r8, W[8][2], r5)
			r5 = fma(r7, W[11][3], r6)
			r6 = fma(r7, W[10][3], r9)
			r9 = fma(r7, W[9][3], r10)
			r10 = fma(r7, W[8][3], r11)
			r7 = (r5 + W[11][4])
			r5 = (r6 + W[10][4])
			r6 = (r9 + W[9][4])
			r9 = (r10 + W[8][4])
			r3 = r9
			r4 = r6
			r1 = r5
			r2 = r7
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

