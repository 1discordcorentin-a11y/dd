-- oink.industries
-- lua source: lua/zarev/vp/za0566/ew0566_moguru__line_random.lua
local H = ...
local abs = H.abs
local band = H.band
local bnot = H.bnot
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local tobit = H.tobit
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.ScaleAttr[4]
			r2 = A.EmtMat2Attr[1]
			r7 = A.EmtMat2Attr[2]
			r8 = A.EmtMat2Attr[3]
			r9 = A.EmtMat2Attr[4]
			r10 = A.EmtMat1Attr[1]
			r11 = A.EmtMat1Attr[2]
			r12 = A.EmtMat1Attr[3]
			r13 = A.EmtMat1Attr[4]
			r14 = A.EmtMat0Attr[1]
			r15 = A.EmtMat0Attr[2]
			r16 = A.EmtMat0Attr[3]
			r17 = A.EmtMat0Attr[4]
			r18 = A.RandomAttr[3]
			r19 = A.RandomAttr[2]
			r20 = (r4 * 2.0)
			r21 = floor(r20)
			r20 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r24 = (r1 + D[2][4])
			r25 = A.LocalVecAttr[1]
			r26 = A.LocalVecAttr[2]
			r27 = A.LocalVecAttr[3]
			r28 = (r21 > 0.0)
			r29 = (r28 and 1.0 or 0.0)
			r28 = (r21 < 0.0)
			r21 = (r28 and 1.0 or 0.0)
			r28 = (0.0 - r21)
			r21 = (r28 + r29)
			r29 = (r3 + 0)
			r28 = (r24 * (-0.014499555797527194))
			r30 = exp2(r28)
			r28 = fma((-99.499256401085219), r30, 99.499256401085219)
			r30 = (0.0 - r28)
			r28 = (r24 + r30)
			r30 = (r28 * 100.00009536752259)
			r28 = (r30 * 0)
			r30 = (r28 * 0)
			r31 = (r28 * (-1))
			r32 = (r28 * 0)
			r28 = (r24 * (-0.014499555797527194))
			r24 = exp2(r28)
			r28 = fma(r24, (-100.00009536752259), 100.00009536752259)
			r24 = fma(r28, r25, r30)
			r30 = fma(r28, r26, r31)
			r31 = fma(r29, 0, 1)
			r26 = fma(r29, (-5.4999998403447021), 2.5)
			r29 = fma(r28, r27, r32)
			r28 = (r19 * 2.0)
			r27 = fma(r24, r5, r20)
			r24 = floor(r28)
			r28 = fma(r30, r5, r22)
			r22 = (r18 * 2.0)
			r30 = fma(r29, r5, r23)
			r5 = floor(r22)
			r22 = (r3 + (-0.49000000953674316))
			r23 = (r27 * r2)
			r2 = (r27 * r10)
			r10 = (r27 * r14)
			r14 = (r3 + (-0.14000000059604645))
			r27 = fma((-0.78431369340772616), r22, 0.89999997615814209)
			r29 = fma(r28, r7, r23)
			r23 = fma(r28, r11, r2)
			r2 = fma(r28, r15, r10)
			r28 = fma(0, r14, 1)
			r15 = (r24 < 0.0)
			r10 = (r15 and 1.0 or 0.0)
			r15 = fma((-2.3714286334660573), r14, 1.7300000190734863)
			r14 = fma(r30, r8, r29)
			r8 = fma(r30, r12, r23)
			r12 = fma(r30, r16, r2)
			r30 = (r5 < 0.0)
			r2 = (r30 and 1.0 or 0.0)
			r30 = (r19 + r18)
			r16 = (r5 > 0.0)
			r5 = (r16 and 1.0 or 0.0)
			r16 = fma(0, r22, 1)
			K[14] = (r12 + r17)
			K[13] = (r14 + r9)
			r9 = (r24 > 0.0)
			r24 = (r9 and 1.0 or 0.0)
			r9 = (r3 >= 0)
			r14 = (r9 and 1.0 or 0.0)
			K[20] = (r8 + r13)
			r8 = (0.0 - W[17][1])
			r13 = (K[14] + r8)
			r8 = (0.0 - r2)
			r2 = (r8 + r5)
			r8 = (r3 >= 0.14000000059604645)
			r5 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r10)
			r10 = (r8 + r24)
			r24 = fma(r14, (-1), 1)
			r8 = (r4 + r19)
			r9 = (0.0 - W[17][2])
			r12 = (K[20] + r9)
			r9 = (r13 * r13)
			r17 = fma(r14, (-2.5), 2.5)
			r22 = (0.0 - r5)
			r23 = fma(r14, r22, r14)
			r22 = (0.0 - K[14])
			r14 = (r22 + W[17][1])
			r22 = fma(r8, 0.5, (-0.5))
			r8 = (0.0 - W[17][3])
			r29 = (K[13] + r8)
			r8 = fma(r12, r12, r9)
			r9 = abs(r14)
			r11 = (r9 == 0.0)
			r9 = (r22 * 0)
			r22 = (r3 >= 0.49000000953674316)
			r7 = (r22 and 1.0 or 0.0)
			r22 = fma(r29, r29, r8)
			r8 = rsq(r22)
			r22 = (0.0 - K[13])
			r20 = (r22 + W[17][3])
			r22 = fma(r26, r23, r17)
			r17 = fma(r31, r23, r24)
			r24 = (0.0 - r7)
			r23 = fma(r5, r24, r5)
			r5 = abs(r20)
			r24 = (r5 == 0.0)
			r5 = (r24 and r11)
			r24 = fma(r30, 0.5, (-0.5))
			r30 = (r3 >= 1)
			r3 = (r30 and 1.0 or 0.0)
			r30 = (r4 + r18)
			r31 = fma(r9, 2.0, 0)
			r9 = (0.0 - r8)
			K[17] = (r13 * r9)
			r9 = (r10 * 0)
			r10 = fma(r28, r23, r17)
			r28 = fma(r15, r23, r22)
			r15 = (r24 * 0)
			r24 = (0.0 - r8)
			K[24] = (r12 * r24)
			r24 = fma(K[17], 0, r13)
			r13 = (0.0 - r3)
			r23 = fma(r7, r13, r7)
			r13 = ((r5 and tobit(-1) or 0))
			r7 = fma(r30, 0.5, (-0.5))
			r30 = r1
			if r5 then
				r22 = (0.0 - K[13])
				r17 = (0.0 - W[17][3])
				r26 = (r22 < r17)
				r22 = ((r26 and tobit(-1) or 0))
			else
				r22 = (-1)
			end
			r26 = (r31 * r9)
			r9 = fma(K[24], 0, r12)
			r12 = (r24 * r24)
			r24 = fma(r27, r23, r28)
			r28 = (0.0 - r8)
			K[27] = (r29 * r28)
			r28 = (r7 * 0)
			r7 = fma(r26, (-2.0), r31)
			r31 = A.ScaleAttr[2]
			r26 = (r21 * 0)
			r21 = fma(r9, r9, r12)
			r12 = (r4 + (-0.5))
			r4 = fma(K[27], 0, r29)
			r29 = fma(r28, 2.0, 0)
			r28 = fma(r15, 2.0, 0)
			r15 = (0.0 - K[14])
			r9 = (0.0 - W[17][1])
			r27 = (r15 > r9)
			r9 = (r27 and r5)
			r27 = (r2 * 0)
			r2 = f2i(r12)
			if r5 then
				r15 = bnot(r22)
				r22 = (((r15 ~= 0)) and 0.0 or 3.1415927410125732)
				r15 = r22
			else
				r15 = 0
			end
			r22 = fma(r16, r23, r10)
			r23 = (r19 + (-0.5))
			r19 = fma(r4, r4, r21)
			r4 = (r12 * 0)
			r12 = (r29 * r26)
			r26 = abs(r20)
			r21 = (r26 == 0.0)
			r26 = (((r21 and tobit(-1) or 0)) == 0)
			r10 = (((r21 and tobit(-1) or 0)) < 0)
			r21 = (r28 * r27)
			r27 = (r18 + (-0.5))
			r18 = f2i(r15)
			if r5 then
				r16 = (0.0 - r15)
				r15 = (r16 + (-0.0))
				r2 = f2i(r15)
			end
			r15 = (r23 * 0)
			r23 = sqrt(r19)
			r19 = fma(r3, 1, r22)
			r22 = fma(r12, (-2.0), r29)
			r12 = fma(r21, (-2.0), r28)
			r28 = (r27 * 0)
			r27 = fma(r3, 0.5, r24)
			r24 = f2i(r19)
			if r9 then
				r18 = r2
			end
			r2 = (r6 * r19)
			r19 = fma(r7, r1, r4)
			r7 = fma(r12, r1, r15)
			r15 = fma(r22, r1, r28)
			r22 = (r27 * r31)
			if r5 then
				r24 = r18
			end
			r18 = (not r26)
			r26 = (r10 or r18)
			r18 = (r11 and r26)
			r11 = r24
			r26 = i2f(r24)
			if (not r18) then
				r18 = abs(r14)
				r24 = (r18 == i2f(2139095040))
				r18 = abs(r20)
				r10 = (r18 == i2f(2139095040))
				r18 = (((r10 and tobit(-1) or 0)) == 0)
				r5 = (((r10 and tobit(-1) or 0)) < 0)
				r10 = abs(r20)
				r31 = (r10 == i2f(2139095040))
				r10 = (r31 and r24)
				if r10 then
					r31 = (0.0 - K[13])
					r27 = (0.0 - W[17][3])
					r28 = (r31 < r27)
					r13 = ((r28 and tobit(-1) or 0))
				end
				if r10 then
					r11 = 1061752795
				end
				r28 = (0.0 - K[14])
				r27 = (0.0 - W[17][1])
				r31 = (r28 > r27)
				r27 = (r31 and r10)
				r31 = i2f(r11)
				if r10 then
					r28 = bnot(r13)
					r13 = (((r28 ~= 0)) and i2f(r11) or 2.356194496154785)
					r31 = r13
				end
				r13 = r31
				if r10 then
					r10 = (0.0 - r31)
					r31 = (r10 + (-0.0))
					r30 = r31
				end
				if r27 then
					r13 = r30
				end
				r30 = (not r18)
				r18 = (r5 or r30)
				r30 = (r24 and r18)
				r26 = r13
				if (not r30) then
					r30 = abs(r20)
					r13 = abs(r14)
					r18 = mx(r30, r13)
					r13 = abs(r20)
					r30 = abs(r14)
					r24 = mn(r13, r30)
					r30 = (0.0 - K[13])
					r13 = (0.0 - W[17][3])
					r5 = (r30 < r13)
					r13 = (r18 >= 16.0)
					r30 = r18
					r27 = r24
					if r13 then
						r31 = (r18 * 0.0625)
						r30 = r31
					end
					if r13 then
						r13 = (r24 * 0.0625)
						r27 = r13
					end
					r13 = (1.0 / r30)
					r30 = abs(r14)
					r14 = abs(r20)
					r20 = (r30 > r14)
					r14 = (r13 * r27)
					r13 = (r14 * r14)
					r27 = (r13 + 11.3353882)
					r30 = fma(r13, (-0.8233629465103149), (-5.67486715))
					r24 = fma(r13, r27, 28.84246826171875)
					r27 = fma(r13, r30, (-6.565555095672607))
					r30 = fma(r13, r24, 19.696670532226562)
					r24 = (r13 * r27)
					r27 = (1.0 / r30)
					r30 = (r14 * r24)
					r24 = fma(r27, r30, r14)
					r14 = r24
					if r20 then
						r20 = (0.0 - r24)
						r24 = (r20 + 1.57079637)
						r14 = r24
					end
					r24 = (0.0 - K[14])
					r20 = (0.0 - W[17][1])
					r30 = (r24 > r20)
					r20 = r14
					if r5 then
						r5 = (0.0 - r14)
						r14 = (r5 + 3.14159274)
						r20 = r14
					end
					r26 = r20
					if r30 then
						r30 = (0.0 - r20)
						r20 = (r30 + (-0.0))
						r26 = r20
					end
				end
			end
			r20 = (0.0 - r26)
			r26 = (r7 + r20)
			K[15] = fma(K[17], 0, K[14])
			r7 = (r8 * r23)
			r23 = (r22 * D[3][3])
			r22 = (r2 * D[3][2])
			r2 = cos(r15)
			r8 = (0.0 - W[17][1])
			r20 = (K[15] + r8)
			r8 = sin(r15)
			r15 = sin(r19)
			r30 = cos(r19)
			K[21] = fma(K[24], 0, K[20])
			r19 = sin(r26)
			r14 = (r20 * r20)
			r20 = cos(r26)
			K[25] = (r23 * r7)
			K[22] = (r22 * r7)
			r22 = (0.0 - W[17][2])
			r23 = (K[21] + r22)
			K[9] = (r2 * r15)
			K[8] = fma(K[27], 0, K[13])
			r22 = fma(r23, r23, r14)
			K[10] = (r2 * r30)
			r14 = (r19 * r15)
			r23 = (r30 * r20)
			K[12] = (r2 * r20)
			K[11] = (0.0 - r8)
			r2 = (r15 * r20)
			r20 = (r19 * r30)
			K[16] = fma(r8, r23, r14)
			r14 = (0.0 - W[17][3])
			r23 = (K[8] + r14)
			r14 = (0.0 - r20)
			K[18] = fma(r8, r2, r14)
			r8 = fma(r23, r23, r22)
			r22 = sqrt(r8)
			K[26] = (1.0 / r7)
			K[7] = (0.0 - K[15])
			r7 = mn(r22, 3)
			K[28] = (0.0 - K[21])
			K[19] = (r7 * 0.33333333333333331)
			K[23] = (0.0 - K[8])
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
			r4 = 0
			r3 = 1
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 1, r9)
			r9 = (K[25] * r8)
			r8 = (K[22] * r5)
			r5 = (r9 * K[11])
			r7 = (r9 * K[10])
			r6 = fma(r8, K[12], r5)
			r5 = (r9 * K[9])
			r9 = fma(r8, K[16], r7)
			r7 = (K[14] + r6)
			r6 = fma(r8, K[18], r5)
			r8 = (K[20] + r9)
			r9 = fma(K[17], 0, r7)
			r7 = (K[13] + r6)
			r6 = fma(K[24], 0, r8)
			r8 = (K[7] + r9)
			r9 = fma(K[27], 0, r7)
			r7 = (K[28] + r6)
			r6 = (0.0 + r8)
			r8 = (K[23] + r9)
			r9 = (0.0 + r7)
			r7 = (r6 * K[26])
			r6 = (0.0 + r8)
			r8 = (r9 * K[26])
			r9 = fma(K[19], r7, K[15])
			r7 = (r6 * K[26])
			r6 = fma(K[19], r8, K[21])
			r8 = (r9 * W[11][1])
			r5 = (r9 * W[10][1])
			r10 = (r9 * W[9][1])
			r11 = (r9 * W[8][1])
			r9 = fma(K[19], r7, K[8])
			r7 = fma(r6, W[11][2], r8)
			r8 = fma(r6, W[10][2], r5)
			r5 = fma(r6, W[9][2], r10)
			r10 = fma(r6, W[8][2], r11)
			r6 = fma(r9, W[11][3], r7)
			r7 = fma(r9, W[10][3], r8)
			r8 = fma(r9, W[9][3], r5)
			r5 = fma(r9, W[8][3], r10)
			r10 = (r6 + W[11][4])
			r6 = (r7 + W[10][4])
			r7 = (r8 + W[9][4])
			r8 = (r5 + W[8][4])
			r2 = r8
			r4 = r7
			r1 = r6
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

