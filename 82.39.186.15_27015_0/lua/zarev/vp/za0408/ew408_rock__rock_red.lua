-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew408_rock__rock_red.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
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
			r4 = A.RandomAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = A.ScaleAttr[1]
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = sqrt(r10)
			r12 = (r7 > 0.0)
			r7 = (r9 > 0.0)
			r9 = (r11 > 0.0)
			r11 = r5
			if r12 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = (r8 + r5)
			r5 = r2
			if r7 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r5 = 0
			end
			K[24] = r5
			if (not r12) then
				r11 = 0
			end
			K[15] = r11
			if r9 then
				r11 = rsq(r10)
				r10 = r11
			else
				r10 = 0
			end
			r11 = r10
			if r12 then
				r10 = (r5 * D[8][1])
				K[15] = r10
			end
			if r12 then
				r10 = (r5 * D[9][1])
				K[8] = r10
			else
				K[8] = 0
			end
			if r7 then
				r10 = (r6 * D[8][2])
				r8 = r10
			else
				r8 = 0
			end
			K[20] = r8
			if r7 then
				r8 = (r6 * D[9][2])
				r10 = r8
			else
				r10 = 0
			end
			K[11] = r10
			if r12 then
				r12 = (r5 * D[10][1])
				K[24] = r12
			end
			if r7 then
				r12 = (r6 * D[10][2])
				r2 = r12
			end
			K[25] = r2
			if (not r7) then
				K[25] = 0
			end
			if (not r7) then
				K[11] = 0
			end
			if (not r7) then
				K[20] = 0
			end
			if (not r9) then
				r11 = 0
			end
			K[21] = r11
			if r9 then
				r7 = (r11 * D[8][3])
				K[23] = r7
			else
				K[23] = 0
			end
			if r9 then
				r7 = (r11 * D[9][3])
				K[7] = r7
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r11 * D[10][3])
				K[21] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r7 = A.ScaleAttr[2]
			r2 = (r4 + r9)
			r12 = (r9 + r11)
			r6 = (r4 + r11)
			r5 = fma(r2, 0.5, (-0.5))
			r2 = fma(r12, 0.5, (-0.5))
			r12 = fma(r6, 0.5, (-0.5))
			r6 = (r9 * 2.0)
			r10 = floor(r6)
			r6 = (r4 * 2.0)
			r8 = floor(r6)
			r6 = (r3 + 0)
			r14 = (r11 * 2.0)
			r15 = (r8 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = floor(r14)
			r14 = (r8 > 0.0)
			r8 = (r14 and 1.0 or 0.0)
			r14 = (r10 < 0.0)
			r17 = (r14 and 1.0 or 0.0)
			r14 = (r10 > 0.0)
			r10 = (r14 and 1.0 or 0.0)
			r14 = fma(r6, 0, 1)
			r18 = fma(r6, 0, 1)
			r19 = fma(r6, 0, 1)
			r6 = (0.0 - r17)
			r17 = (r6 + r10)
			r10 = (r12 * 0)
			r12 = (r2 * 0)
			r2 = (r15 < 0.0)
			r6 = (r2 and 1.0 or 0.0)
			r2 = (r5 * 0)
			r5 = (r15 > 0.0)
			r15 = (r5 and 1.0 or 0.0)
			r5 = fma(r10, 2.0, 0.17453292012214661)
			r10 = (r3 >= 1)
			r20 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r16)
			r16 = (r10 + r8)
			r8 = fma(r12, 2.0, 0.0087266461923718452)
			r12 = fma(r2, 2.0, 0)
			r2 = (0.0 - r6)
			r6 = (r2 + r15)
			r15 = (r1 * (-0.058893721300315914))
			r2 = (r3 >= 0)
			r3 = (r2 and 1.0 or 0.0)
			r2 = exp2(r15)
			r15 = fma(r3, (-1), 1)
			r10 = A.ScaleAttr[3]
			r21 = (0.0 - r20)
			r22 = fma(r3, r21, r3)
			r21 = fma(r3, (-1), 1)
			r23 = (r17 * 0)
			r17 = fma(r3, (-1), 1)
			r3 = (r1 + D[2][4])
			r1 = fma(r18, r22, r15)
			r15 = fma(r14, r22, r21)
			r21 = fma(r2, (-24.99998658896212), 24.99998658896212)
			r2 = fma(r19, r22, r17)
			r19 = fma(r20, 1, r1)
			r1 = (r6 * 0)
			r6 = (r16 * 0)
			r16 = fma(r20, 1, r15)
			r15 = fma(r20, 1, r2)
			r2 = (r19 * r7)
			r19 = A.InitRotateAttr[1]
			r7 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r22 = (r8 * r1)
			r17 = (r13 * r16)
			r13 = (r12 * r23)
			r16 = (r15 * r10)
			r10 = (r5 * r6)
			r15 = fma(r22, (-2.0), r8)
			r8 = A.ScaleAttr[4]
			r22 = fma(r13, (-2.0), r12)
			r12 = fma(r10, (-2.0), r5)
			r5 = (r3 * r3)
			r10 = (r1 * r7)
			r1 = (r23 * r19)
			r23 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r18 = (r6 * r20)
			r6 = (r5 * 0)
			r5 = fma(r10, (-2.0), r7)
			r7 = fma(r1, (-2.0), r19)
			r19 = fma(r18, (-2.0), r20)
			r20 = (r6 * 0.5)
			r18 = (r20 * (-1))
			r20 = (r6 * 0.5)
			r1 = (r20 * 0)
			r20 = (r6 * 0.5)
			r6 = (r20 * 0)
			r20 = (r9 + (-0.5))
			r9 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r24 = A.LocalPosAttr[3]
			r25 = fma(r3, r14, r6)
			r6 = (r4 + (-0.5))
			r4 = fma(r20, 0, r5)
			r20 = (r11 + (-0.5))
			r11 = fma(r6, 0.87266463041305542, r7)
			r6 = fma(r3, r23, r1)
			r1 = fma(r3, r13, r18)
			r13 = fma(r20, 6.2831854820251465, r19)
			K[16] = (r16 * D[3][4])
			r16 = fma(r22, r21, r11)
			r22 = fma(r12, r21, r13)
			r12 = fma(r15, r21, r4)
			r15 = fma(r6, r8, r9)
			r9 = fma(r1, r8, r10)
			r10 = fma(r25, r8, r24)
			K[10] = (r17 * D[3][2])
			K[22] = (r2 * D[3][3])
			r2 = (r15 * D[6][1])
			r17 = (r15 * D[4][1])
			r24 = cos(r16)
			r8 = (r15 * D[5][1])
			r15 = sin(r16)
			r16 = cos(r22)
			r25 = fma(r9, D[6][2], r2)
			r2 = sin(r22)
			r22 = fma(r9, D[4][2], r17)
			r17 = sin(r12)
			r1 = fma(r9, D[5][2], r8)
			r8 = cos(r12)
			r12 = fma(r10, D[6][3], r25)
			r25 = fma(r10, D[4][3], r22)
			r22 = fma(r10, D[5][3], r1)
			K[29] = (r24 * r16)
			K[17] = (0.0 - r2)
			r1 = (r17 * r24)
			r10 = (r24 * r8)
			r24 = (r15 * r8)
			K[14] = (r16 * r8)
			r8 = (r17 * r15)
			K[13] = (r16 * r15)
			K[12] = (r17 * r16)
			r16 = (0.0 - r1)
			K[26] = fma(r2, r24, r16)
			K[9] = fma(r2, r10, r8)
			r16 = (0.0 - r24)
			K[19] = fma(r2, r1, r16)
			K[28] = fma(r2, r8, r10)
			K[30] = (r25 + D[4][4])
			K[27] = (r12 + D[6][4])
			K[18] = (r22 + D[5][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[16] * r7)
			r7 = (K[10] * r8)
			r8 = (K[22] * r5)
			r5 = (r8 * K[17])
			r9 = fma(r7, K[14], r5)
			r5 = (r8 * K[29])
			r10 = (r8 * K[13])
			r11 = fma(r7, K[9], r5)
			r5 = (0.0 * r8)
			r8 = fma(r7, K[26], r10)
			r10 = fma(0.0, r7, r5)
			r7 = fma(K[12], r6, r9)
			r9 = fma(0.0, r6, r10)
			r10 = fma(K[19], r6, r11)
			r11 = (0.0 + r7)
			r7 = fma(K[28], r6, r8)
			r8 = (r11 * K[15])
			r6 = (0.0 + r10)
			r10 = (r11 * K[24])
			r5 = (r11 * K[8])
			r11 = fma(r6, K[20], r8)
			r8 = (0.0 + r7)
			r7 = fma(r6, K[25], r10)
			r10 = fma(r6, K[11], r5)
			r6 = (r9 + 1.0)
			r9 = fma(r8, K[23], r11)
			r11 = fma(r8, K[21], r7)
			r7 = fma(r8, K[7], r10)
			r10 = fma(K[30], r6, r9)
			r9 = fma(K[27], r6, r11)
			r11 = fma(K[18], r6, r7)
			r7 = (r10 * W[0][1])
			r6 = (r10 * W[1][1])
			r8 = fma(r11, W[0][2], r7)
			r7 = (r10 * W[2][1])
			r5 = fma(r11, W[1][2], r6)
			r6 = fma(r9, W[0][3], r8)
			r8 = fma(r11, W[2][2], r7)
			r7 = fma(r9, W[1][3], r5)
			r5 = (r6 + W[0][4])
			r6 = fma(r9, W[2][3], r8)
			r8 = (r7 + W[1][4])
			r7 = (r6 + W[2][4])
			r6 = (r7 + 0.10000000149011612)
			r7 = (r10 * W[9][1])
			r12 = (r10 * W[11][1])
			r13 = (r10 * W[3][1])
			r14 = (r10 * W[8][1])
			r10 = fma(r11, W[11][2], r12)
			r12 = fma(r11, W[9][2], r7)
			r7 = fma(r11, W[3][2], r13)
			r13 = fma(r11, W[8][2], r14)
			r11 = fma(r9, W[11][3], r10)
			r10 = fma(r9, W[3][3], r7)
			r7 = fma(r9, W[9][3], r12)
			r12 = fma(r9, W[8][3], r13)
			r13 = (r10 + W[3][4])
			r10 = (r11 + W[11][4])
			r11 = (r5 * W[7][1])
			r9 = (r5 * W[6][1])
			r5 = fma(r8, W[7][2], r11)
			r11 = fma(r8, W[6][2], r9)
			r9 = fma(r6, W[7][3], r5)
			r5 = fma(r6, W[6][3], r11)
			r11 = fma(r13, W[7][4], r9)
			r9 = (1.0 / r11)
			r11 = fma(r13, W[6][4], r5)
			r5 = (r11 * r9)
			r11 = (r12 + W[8][4])
			r12 = (r7 + W[9][4])
			r7 = (r5 * r10)
			r4 = r11
			r3 = r12
			r1 = r7
			r2 = r10
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

