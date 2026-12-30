-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_end__dorm.lua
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
			K[18] = r4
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
			r8 = r5
			r12 = (r9 + r6)
			if r10 then
				r6 = (r4 * D[8][1])
				K[20] = r6
			else
				K[20] = 0
			end
			if r10 then
				r6 = (r4 * D[9][1])
				K[21] = r6
			else
				K[21] = 0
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
			r6 = r9
			if r2 then
				r9 = (r5 * D[9][3])
				r13 = r9
			else
				r13 = 0
			end
			if r10 then
				r10 = (r4 * D[10][1])
				K[18] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[11] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				r8 = r11
			end
			if (not r2) then
				r6 = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.ScaleAttr[2]
			r11 = A.ScaleAttr[3]
			r5 = (r3 + 0)
			r7 = (r3 >= 0.10999999940395355)
			r10 = (r7 and 1.0 or 0.0)
			r7 = fma(r5, (-2.9999998645348973), 1)
			r4 = fma(r5, (-2.9999998645348973), 1)
			r9 = (r3 >= 0)
			r14 = (r9 and 1.0 or 0.0)
			r9 = fma(r5, (-2.9999998645348973), 1)
			r5 = fma(r14, (-1), 1)
			r15 = (0.0 - r10)
			r16 = fma(r14, r15, r14)
			r15 = (r3 + (-0.10999999940395355))
			r17 = fma(r7, r16, r5)
			r5 = (r3 >= 0.27000001072883606)
			r7 = (r5 and 1.0 or 0.0)
			r5 = fma(r14, (-1), 1)
			r18 = fma(r15, (-1.6250000116415313), 0.67000001668930054)
			r19 = fma(r15, (-1.6250000116415313), 0.67000001668930054)
			r20 = fma(r15, (-1.6250000116415313), 0.67000001668930054)
			r15 = fma(r14, (-1), 1)
			r14 = (0.0 - r7)
			r21 = fma(r10, r14, r10)
			r14 = (r3 >= 1)
			r10 = (r14 and 1.0 or 0.0)
			r14 = (r3 + (-0.27000001072883606))
			r3 = fma(r4, r16, r5)
			r5 = A.ScaleAttr[4]
			r4 = (r1 + D[2][4])
			r1 = fma(r9, r16, r15)
			r9 = fma(r18, r21, r17)
			r18 = A.LocalVecAttr[1]
			r17 = A.LocalVecAttr[2]
			r16 = A.LocalVecAttr[3]
			r15 = (0.0 - r10)
			r22 = fma(r7, r15, r7)
			r7 = fma((-0.56164383897192605), r14, 0.40999999642372131)
			r15 = fma((-0.56164383897192605), r14, 0.40999999642372131)
			r23 = fma((-0.56164383897192605), r14, 0.40999999642372131)
			r14 = fma(r19, r21, r3)
			r19 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r24 = A.LocalPosAttr[3]
			r25 = fma(r20, r21, r1)
			r1 = fma(r7, r22, r9)
			r9 = (r4 * r4)
			r7 = fma(r15, r22, r14)
			r15 = fma(r23, r22, r25)
			r22 = (r9 * 0)
			r9 = fma(r10, 0, r1)
			r1 = fma(r10, 0, r7)
			r7 = fma(r10, 0, r15)
			r15 = (r22 * 0.5)
			r10 = (r15 * (-1))
			r15 = (r22 * 0.5)
			r25 = (r15 * 0)
			r15 = (r22 * 0.5)
			r22 = (r15 * 0)
			r15 = (r12 * r9)
			r9 = fma(r4, r18, r22)
			r22 = (r7 * r11)
			r11 = fma(r4, r17, r10)
			r10 = fma(r4, r16, r25)
			r25 = (r1 * r2)
			K[8] = (r15 * D[3][2])
			r15 = fma(r9, r5, r19)
			K[9] = (r22 * D[3][4])
			r22 = fma(r11, r5, r3)
			r3 = fma(r10, r5, r24)
			K[12] = (r25 * D[3][3])
			r25 = (r15 * D[4][1])
			r10 = (r15 * D[6][1])
			r5 = (r15 * D[5][1])
			r15 = fma(r22, D[4][2], r25)
			r25 = fma(r22, D[6][2], r10)
			r10 = fma(r22, D[5][2], r5)
			r5 = fma(r3, D[4][3], r15)
			r15 = fma(r3, D[6][3], r25)
			r25 = fma(r3, D[5][3], r10)
			K[19] = (0.0 - r6)
			K[13] = (r5 + D[4][4])
			K[17] = (0.0 - r8)
			K[15] = (r15 + D[6][4])
			K[16] = (0.0 - r13)
			K[10] = (r25 + D[5][4])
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
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r8)
			r8 = (K[9] * r7)
			r7 = (K[12] * r5)
			r5 = (r6 * K[20])
			r9 = (r6 * K[18])
			r10 = (r6 * K[21])
			r6 = fma(r8, K[14], r5)
			r5 = fma(r8, K[11], r9)
			r9 = fma(r8, K[7], r10)
			r8 = fma(r7, K[19], r6)
			r6 = fma(r7, K[17], r5)
			r5 = fma(r7, K[16], r9)
			r7 = (K[13] + r8)
			r8 = (K[15] + r6)
			r6 = (K[10] + r5)
			r5 = (r7 * W[11][1])
			r9 = (r7 * W[10][1])
			r10 = (r7 * W[8][1])
			r11 = (r7 * W[9][1])
			r7 = fma(r6, W[11][2], r5)
			r5 = fma(r6, W[10][2], r9)
			r9 = fma(r6, W[8][2], r10)
			r10 = fma(r6, W[9][2], r11)
			r6 = fma(r8, W[11][3], r7)
			r7 = fma(r8, W[10][3], r5)
			r5 = fma(r8, W[8][3], r9)
			r9 = fma(r8, W[9][3], r10)
			r8 = (r6 + W[11][4])
			r6 = (r7 + W[10][4])
			r7 = (r5 + W[8][4])
			r5 = (r9 + W[9][4])
			r2 = r7
			r4 = r5
			r1 = r6
			r3 = r8
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

